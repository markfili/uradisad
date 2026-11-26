# HR AKTIVIZAM: data contract, Python build and static website (steps 1, 2 and 2a)

*   **Author:** Marko Filipović
*   **Status:** Approved for implementation (revised after review and re-review, 2026-11-26)
*   **Date:** 2026-11-26

--------------------------------------------------------------------------------

## Overview

HR AKTIVIZAM is a curated directory of Croatian and EU open data, civic tech and activism resources. Today it exists as a Flutter Android app and a Flutter web build deployed on Vercel at `https://uradisad.vercel.app/`. Its 44 listings are hand-curated in `data/sources.yaml`, turned into JSON by bash scripts, bundled with the app, and refreshed from GitHub raw.

**Terms.** The *curator* (also called the *owner*) is the one person who maintains the catalog and makes the decisions recorded here. A *listing* is one catalog entry; the code calls it a source (`ActivismSource`, `sources.yaml`), and its web path is `/izvori/`.

`reviews/concepts_brief.md` orders the work in six steps, each of which can ship on its own:

| Step | Content | Covered here |
| --- | --- | --- |
| 1 | Data contract: stable IDs and a schema version | Yes |
| 2 | Python build: the merge moves from bash to Python, with validation and "curated text wins" | Yes |
| 2a | Static website and the first event note (ZGBit #12) | Yes |
| 3 | Taxonomy redo and content refresh | No |
| 4 | Resources and `uses` | No |
| 5 | Notes in the Android app | No |
| 6 | Play relaunch | No |

This document covers steps 1, 2 and 2a:

1.  **Data contract.** Every listing gets a stable ID, and the generated data gets a schema version.
2.  **Python build.** The merge step moves from bash/yq/jq to Python. It validates references and makes the curated description always win.
3.  **Static website and first note.** The same build renders a static HTML site that replaces Flutter web: a catalog page, a page per listing, note pages, a privacy page and an about page. The first event note (ZGBit #12) is published, so its link can be shared.

## The Problem

**The curator's real workflow is copy-pasting lists.** After an event, the curator writes a text list of the projects presented there (names, links, descriptions) and pastes it into messaging-app channels. The text gets long, it is formatted differently in every app, it cannot be updated once sent, and the context is lost: readers cannot see what else is in the catalog or find related projects.

**The goal is to share one link instead.** Opening it should show a readable page about the event, with the related listings, and with a proper link preview (title, summary, image) in WhatsApp, Telegram, Signal or Viber.

**The current setup cannot deliver that.**

*   **One page for every link.** The live web version is the Flutter build on Vercel (`vercel.json` + `build.sh`: Vercel installs Flutter, runs `flutter build web`, and rewrites every path to `/index.html`). Messaging apps read meta tags from the HTML without running JavaScript, so every shared link shows the same bare preview. `web/index.html` has no Open Graph tags at all, only `<title>URADI SAD</title>`.
*   **No place for event context.** The data model has no entity for an event or its notes. The only "event" is `type: event` on 3 listings.
*   **Listings cannot be referenced.** A note has to point at listings, but listings have no stable ID: the URL is the key everywhere (`lib/data/activism_source.dart:28-41`, `scripts/merge_sources.sh:43`). If a project changes its URL, every reference to it breaks.
*   **Curated descriptions get overwritten.** The merge script lets each website's own Open Graph text win by default (`scripts/merge_sources.sh:65-75`). Only the 13 listings marked `description_source: editorial` always show the curated description. For the other 31, the site's own text wins whenever it exists, so anything the curator writes, including the descriptions a note relies on, can be replaced on the next build. (Counts from `data/sources.yaml`, 2026-11-26.)
*   **The bash merge cannot take on joins and checks.** It makes one yq call per field per listing, and cross-entity joins, ID uniqueness and dangling-reference checks do not fit that stack.

## Goals

*   **Shareable note page.** The ZGBit #12 note is live at a stable public URL. Pasting that URL into WhatsApp, Telegram and Signal shows a preview with the note's own title, summary and image.
*   **Stable IDs.** Every listing, event series and event has a unique, human-readable slug ID. Every reference between entities uses IDs, never URLs.
*   **Builds fail on bad data.** A duplicate ID, a reference to an ID that does not exist, or a missing required field stops the build with a message naming the file and entry.
*   **Curated text wins.** The curated description in YAML is always published; a site's Open Graph text is used only when a listing has no curated description.
*   **Versioned output.** The generated data carries a `schemaVersion`, so the app and the site can detect a format they do not understand.
*   **Static portal replaces Flutter web.** The site is plain HTML and CSS generated from the same YAML as the app. It has:
    *   a catalog page with search (no category or path filters until step 3), plus an "Iz bilježaka" block with the latest 3 notes;
    *   a page per listing, with "Viđeno na" back-links to notes;
    *   a notes archive and a page per note;
    *   the privacy page at a stable URL (needed for the future Play listing);
    *   an "O projektu" (about) page explaining what the site is for and who it is for;
    *   canonical URLs, `sitemap.xml` and `robots.txt`, a favicon and web manifest, a header menu that collapses at phone width, a skip-to-content link, and a footer with disclaimer, privacy, about and copyright.
*   **One command builds everything.** The command rebuilds both the app's data and the website. The site is served by the existing Vercel project at `https://uradisad.vercel.app/`, with cookie-free Vercel Web Analytics.
*   **The Android app keeps working** on the new data format. The only visible changes are the organizer line in the detail view and the descriptions the curator approves in the one-time description audit (see "Description rule").

## Non-Goals

*   **Taxonomy and content.** No redo of categories or paths (data domains, ways to act, `kind`, the rotating "Želim …" headline) and no rewrite of existing descriptions beyond the one-time audit. The site launches with the current categories and paths. That is step 3.
*   **Resources and links between listings.** No resource listings, `uses` references or technology tags (step 4).
*   **Notes in the Android app** (step 5). The app only has to keep reading its data.
*   **Release and naming.** No Play relaunch or store work (step 6), and no decision on the app's name.
*   **The subdomain.** No subdomain is attached yet. The site launches on `uradisad.vercel.app` (see Open Questions).
*   **No server code.** No backend, user accounts, comments or form handling. Suggestions stay on email.
*   **No feeds.** No news feed, RSS, calendar or upcoming-events listing.
*   **No automated drafting.** No automated LLM pipeline. Note drafting stays a manual session that the curator reviews (see `reviews/concepts_brief.md`, "Content workflow").

## Critical User Journeys (CUJs)

### CUJ 1: Curator publishes a note after an event

*   **Given**: The curator has raw notes from an event (e.g. ZGBit #12) and a local checkout with the Python environment set up.
*   **When**: The curator drafts the note and any new listings with an LLM session (see `reviews/concepts_brief.md`, "Content workflow"), reviews them, saves them as YAML, runs the single build command, checks the result with the local preview, commits and pushes.
*   **Then**:
    *   The build validates the data. Any bad ID or reference stops it with a message naming the file and entry.
    *   `assets/catalog.json` and `site/` are regenerated.
    *   The pre-push hook confirms the build is current.
    *   Vercel publishes the new note page within minutes of the push.

### CUJ 2: A reader opens a shared note link

*   **Given**: The curator pasted `https://<site>/biljeske/zgbit-12/` into a messaging channel.
*   **When**: The messaging app fetches the URL for a preview, and a reader taps it.
*   **Then**:
    *   The preview shows the note's own title, summary and image.
    *   The page shows the event summary and a card for each related listing (title, image, description, blurb), plus links to the event page and to each project.
    *   Each listing card links to the listing's own page, and from there to the full catalog.

### CUJ 3: A reader searches the catalog

*   **Given**: The reader is on the home page.
*   **When**: The reader types "biciklisti" or "proračun" into the search box.
*   **Then**: Matching listings and notes appear as the reader types. Search works in the browser with no server.

### CUJ 4: The Android app picks up new data

*   **Given**: The app is installed with an older bundled `catalog.json`.
*   **When**: The app starts with a network connection.
*   **Then**:
    *   It shows the cached or bundled catalog first, then downloads `assets/catalog.json` from GitHub raw and shows the new listings.
    *   If the downloaded file has a higher `schemaVersion` than the app supports, the app keeps its current data and does not crash.

## Technical Plan (Architecture)

### Data flow

```text
                 curator edits
                      │
   data/sources.yaml  data/series.yaml  data/events/<id>.yaml  data/categories.json
                      │
      ┌───────────────┴───────────────┐
      │ scripts/update.sh (one command)│
      └───────────────┬───────────────┘
                      │
   1. fetch_og_data.sh ───────► data/og_metadata.json        (bash, unchanged, keyed by URL)
   2. capture_screenshots.sh ─► assets/screenshots/<md5>.jpg (bash, unchanged)
   3. build.py  (Python)
        load YAML + OG cache
        validate (IDs, references, required fields)
        resolve descriptions (curated wins)
        derive back-links (listing → notes)
        ├──► assets/catalog.json          → bundled in the app + fetched from GitHub raw
        └──► site/  (Jinja2 → HTML)       → committed, served by Vercel
   4. pagefind --site site ───► site/pagefind/  (search index, committed)
   5. write site/.build-fingerprint

   git push ──► pre-push hook: fingerprint matches inputs? ──no──► push refused
                      │yes
                      ▼
   GitHub (main) ──► Vercel serves site/              (no build step)
                └──► app fetches assets/catalog.json via raw.githubusercontent.com
```

### Entities and files

There are three entity kinds, each in its own place under `data/`. Every entity has an `id`: a lowercase slug of letters, digits and hyphens (`^[a-z0-9]+(-[a-z0-9]+)*$`), written by the curator and never changed once published, because it is part of public URLs.

*   **Listing** (`data/sources.yaml`, the existing file). It gains `id`, `group` is renamed `organizer`, and `language` and `description_source` are removed. Every other field keeps its current meaning; `data/sources.yaml` is the reference for them. `url` stays as the listing's link, and still keys the OG and screenshot caches.
*   **Series** (`data/series.yaml`, new). A recurring event: `id`, `title`, `url`, `description`. Example: `zgbit`.
*   **Event / note** (`data/events/<id>.yaml`, one file per note, new): `id`, `series` (optional series ID), `title`, `date`, `url` (the event page, e.g. Meetup), `summary`, an optional `image` (a file under `data/events/img/`), and `listings`. `listings` is an ordered list of `{id, blurb}` items, and may also hold `{title, url, blurb}` items for projects that are not in the catalog.

**ID migration.** The 44 existing listings get their IDs by hand in one commit (item 1 of the Detailed Implementation Plan). The curator reviews the full list in that diff. Collisions and titles that produce an empty slug are resolved by the curator choosing a different ID. After that commit, an ID is changed only together with a redirect (out of scope until it happens).

### Validation (the build fails on any of these)

*   An `id` is missing, malformed, or used twice within its entity kind.
*   Two listings have the same `url`. (The OG and screenshot caches are keyed by URL.)
*   An event's `series`, or a `listings[].id`, refers to an ID that does not exist.
*   A `listings[]` item has neither an `id` nor both `title` and `url`, or has an empty `blurb`.
*   The same listing `id` appears twice in one event.
*   An event's `date` is not a valid ISO date.
*   A listing's category ID is not in `data/categories.json`.
*   A listing's path is not one of the five path IDs the app defines (`lib/data/activism_path.dart:15-19`).
*   An event's `image` file is missing.

Each error names the file, the entry's `id` (or position), and the field.

### Description rule

The listing's curated `description` from YAML is always used. The OG description from `data/og_metadata.json` is used only when the curated one is empty. The same rule applies to `title`. This replaces the per-entry `description_source` switch and `scripts/update_descriptions.sh`.

**This reverses today's default**, where OG text wins unless a listing is marked `editorial`. A check on 2026-11-26 found:

*   31 listings are not marked `editorial`, and none is marked `description_source: og`;
*   none of the 31 has an empty curated description;
*   for 21 of them the published text already equals the curated text;
*   for 10 of them the published text changes.

Item 1 therefore includes a one-time audit: before the old files are deleted, print the old (`assets/sources.json`) and new (curated) description for those 10 listings side by side. For each one, the curator keeps the curated text or copies the OG text into `description`.

### `assets/catalog.json` (the app's single data file)

```text
{
  "schemaVersion": 2,               // integer; the app rejects any value above the one it supports
  "generatedAt": "2026-…Z",
  "categories": [ {id, nameEn, nameHr, description} … ],   // unchanged shape
  "listings":   [ {id, url, title, description, image, image_og, site_name,
                   categories[], paths[], by{name,url}?, organizer?, type?,
                   region?, socials?, seenAt[]} … ],
  "series":     [ {id, title, url, description} … ],
  "events":     [ {id, series?, title, date, url, summary, image?,
                   listings[{id?, title?, url?, blurb}]} … ]
}
```

*   `seenAt` is derived by the build: the IDs of the events that mention the listing. The website uses it; the app ignores it until step 5.
*   The app ignores `series` and `events` in this phase. They are included so step 5 needs no format change.
*   **Version policy.** `schemaVersion` starts at 2, because the three separate files count as version 1. Adding a field does not change it. Removing or renaming a field, or changing a field's type, increments it.
*   `manifest.json`, `sources.json` and `categories.json` are removed from `assets/`; their content now lives in `catalog.json`.

### Static website

Rendered by `build.py` with Jinja2 into `site/`. Pages (Croatian paths):

| URL | Page | Content |
| --- | --- | --- |
| `/` | Catalog | Search box (Pagefind) and all listing cards in YAML order. An "Iz bilježaka" block with the latest 3 notes; the block is omitted when there are no notes. No filters (see "Site filters at launch" under Open Questions). |
| `/izvori/<id>/` | Listing | Title, screenshot, description, link out, organizer, "Viđeno na" section. |
| `/biljeske/` | Notes archive | All notes, newest first, grouped by the year of each note's `date`. With no notes it still renders, with the line "Još nema bilježaka." |
| `/biljeske/<id>/` | Note | Series and date line, summary, link to the event page, listing cards with blurbs. |
| `/privatnost/` | Privacy | Content from today's `web/privacy.html`, ported into the site template. |
| `/o-projektu/` | About | What the site is, who it is for (civic hackers looking for data; citizens wanting to get involved), how listings are chosen, how to suggest one, and the non-government-affiliation disclaimer. |
| `/sitemap.xml`, `/robots.txt` | For search engines | The sitemap lists every rendered `index.html` page above (including the archive, excluding `404.html`) with absolute URLs from `SITE_URL`. `robots.txt` allows all and points to the sitemap. |

**Page meta contract.** `SITE_NAME` is a build setting, default "HR AKTIVIZAM", so the deferred name change touches one value. Descriptions are cut at the last word boundary before 200 characters, with "…" appended if cut.

| Page | `<title>` | `meta description` / `og:description` | `og:type` | `og:image` |
| --- | --- | --- | --- | --- |
| Catalog | `SITE_NAME` | Fixed tagline (in the template) | `website` | Default image |
| Listing | `<listing title> · SITE_NAME` | Resolved description | `website` | Listing screenshot, else default image |
| Archive | `Bilješke · SITE_NAME` | Fixed text | `website` | Default image |
| Note | `<note title> · SITE_NAME` | Note `summary` | `article`, plus `article:published_time` = `date` | Note `image`, else first referenced listing's screenshot, else default image |
| Privacy, About | `Privatnost · SITE_NAME`, `O projektu · SITE_NAME` | Fixed text | `website` | Default image |

Every page also has `og:title` (same as `<title>` without the suffix), `og:url` (canonical URL), `og:site_name`, `og:image:width`, `og:image:height`, and `twitter:card` = `summary_large_image`.

**Images.**

*   **Sources.** Screenshots are 1280×800 JPEG files of up to 370 KB, named `<md5>.jpg`. The filename is read from the `image` field of `data/og_metadata.json`, never recomputed: it is the MD5 of the URL **plus a trailing newline** (`echo "$url" | md5` in `scripts/fetch_og_data.sh:45`). A listing with no file gets `image: ""` and the site shows the default image.
*   **Published copies.** The build writes each used screenshot to `site/img/<md5>.jpg`, resized to 1200×750, JPEG quality 80. Note images go to `site/img/events/<file>`, resized to at most 1200 px wide. Pillow produces identical bytes for identical input, so a rebuild does not create new git objects unless a source image changes.
*   **Default image.** `site/static/og-default.png`, a copy of the 1024×500 Play feature graphic.
*   **Absolute URLs.** Every `og:image` is `SITE_URL` + the path above, e.g. `https://uradisad.vercel.app/img/<md5>.jpg`.

**Components.**

*   **Listing card:** screenshot (`loading="lazy"`, `alt` = title), title linking to `/izvori/<id>/`, description, organizer if set, and an external link "Otvori stranicu ↗".
*   **Note card** (home block and archive): title linking to the note, the date line, and the summary.
*   **On a note page:** each referenced listing uses the listing card with its blurb below. Each inline `{title, url, blurb}` item is the title as an external link plus the blurb.
*   **"Viđeno na":** an `<h2>Viđeno na</h2>` with a list of links "<note title> (<date>)", omitted when `seenAt` is empty.

**Other site rules.**

*   **Canonical URLs.** Every page has `<link rel="canonical">` built from `SITE_URL`. `SITE_URL` starts as `https://uradisad.vercel.app` and changes once, to the subdomain. Search engines then treat the subdomain as the main address.
*   **Page structure.** `base.html` has a skip-to-content link, `<header>`/`<nav>`/`<main>`/`<footer>` landmarks, and a header menu that collapses at phone width (below 576 px) using a `<details>` element (no JavaScript). Dark mode follows the system setting through Pico; there is no toggle.
*   **Footer.** The non-government-affiliation disclaimer, links to O projektu, Privatnost and the suggest email, and the copyright line (see Open Questions, "Licence").
*   **Icons.** Generated from the 512×512 `assets/icon/icon.png` with Pillow (Lanczos resampling, no padding): `favicon-32.png`, `apple-touch-icon.png` (180 px, flattened onto `#2B4BEE` if transparent), `icon-192.png` and `icon-512.png`. `site.webmanifest` has `name` and `short_name` = `SITE_NAME`, `lang: "hr"`, `start_url: "/"`, `display: "browser"`, `theme_color` and `background_color` = `#2B4BEE`, and the 192 and 512 icons. They replace the icons in `web/`, which is deleted.
*   **Assets.** The CSS is a vendored copy of Pico CSS plus a small `site.css`. The font is the bundled Plus Jakarta Sans from `assets/fonts/`. Nothing loads from a third-party CDN.
*   **Search.** Pagefind indexes listing and note pages. Its default UI is mounted in `<div id="search">` on the home page only. It was the only JavaScript on the site, apart from the Vercel Web Analytics script; step 3 adds `static/filter.js` and uses the Pagefind JavaScript API instead of its default UI. The index in `site/pagefind/` is committed (see Risks).
*   **Redirects and 404.** `vercel.json` sets `cleanUrls: true` and `trailingSlash: true`, so `/biljeske/zgbit-12` redirects to `/biljeske/zgbit-12/` and serves its `index.html`. A separate permanent redirect maps `/privacy.html` to `/privatnost/`; redirects run before `cleanUrls`. Both are checked on the Vercel preview (Verification Plan). `site/404.html` is a plain not-found page.

### Build fingerprint and pre-push hook

The fingerprint answers one question: was the build run after the last change to anything that `site/` or `assets/catalog.json` depends on?

*   **Inputs (the only list; items 14 and 15 of the Detailed Implementation Plan use it):**
    *   `scripts/build.py`, `scripts/catalog/**`, `scripts/templates/**`, `scripts/static/**`;
    *   `data/**`, excluding `data/url_mapping.txt`;
    *   `assets/screenshots/**`, `assets/fonts/**`, `assets/icon/icon.png`;
    *   `vercel.json`, `scripts/requirements.txt`, `scripts/package-lock.json`;
    *   the values of `SITE_URL` and `SITE_NAME`.
*   Outputs are never inputs: `assets/catalog.json` (including `generatedAt`) and everything in `site/`, including `site/pagefind/`.
*   `build.py` writes a SHA-256 of the sorted relative paths and contents of these inputs to `site/.build-fingerprint`.
*   `scripts/hooks/pre-push` runs `build.py --check`, which recomputes the hash with the same code and refuses the push if it differs, telling the curator to run the build.
*   The hook is enabled once per clone with `git config core.hooksPath scripts/hooks`.

### Local preview

`build.py --serve` builds, then serves `site/` at `http://localhost:8000` with Python's built-in HTTP server. Pagefind search does not work from `file://`, so a local server is required.

### Hosting

*   **Vercel:** the existing project stays connected to the GitHub repo. `vercel.json` changes so there is no build command, no install command, `site` is the output directory, and the catch-all rewrite to `/index.html` is removed. `build.sh` is deleted. Vercel redeploys on every push to `main`.
*   **Web Analytics:** Vercel Web Analytics, enabled in the project dashboard and loaded by its script tag in the base template (cookie-free, no banner). The free Hobby plan caps analytics events per month and is for non-commercial use only. Both are acceptable now; revisit if traffic grows or the project ever takes donations.
*   **Domain:** the subdomain is attached later with one CNAME record at the current DNS provider (Open Questions).

### Android app changes

*   `ActivismApi` drops its three endpoints in favour of one, `GET /assets/catalog.json`.
*   `SourceRepository` caches one string under one key. It loads the bundled `assets/catalog.json` and chooses between bundle and cache by `generatedAt`, with today's rule: the cache wins unless both timestamps exist and the bundle's is newer.
*   Parsing checks `schemaVersion`. A value above the supported one is treated like a failed download, so the app keeps its current data.
*   `ActivismSource` gains `id`, renames `group` to `organizer`, and drops `language`. It does not get `seenAt`; the field is added in step 5, when the app shows notes. The detail view shows `organizer` as plain text, not as an uppercase slug.
*   The `Catalog` class and the UI are otherwise unchanged.
*   The Flutter web platform (`web/`) is removed, since the static site replaces it.

### Python environment

*   One shared environment for all Python scripts: `scripts/.venv` (git-ignored), with every dependency pinned in `scripts/requirements.txt`. This includes the build's `jinja2`, `pyyaml`, `pillow` and `pytest`, plus `anthropic` for the suggest scripts. The existing `scripts/suggest/.venv` is deleted.
*   Pagefind runs through `npx` with an exact pinned version in `scripts/package.json`. Node is already needed for the screenshots.

## Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| The pre-push hook is opt-in per clone and skipped by `git push --no-verify`, while Vercel deploys every push. | A stale `site/` goes live. | One curator and one clone; the hook setup is in CLAUDE.md. The Verification Plan's local check runs before each push. |
| A bad push to `main` breaks both outputs at once. | The site and the app feed (GitHub raw) both serve the broken data. | The build refuses invalid data. Rollback is one revert commit, which restores both. Installed apps keep their cache when a download fails to parse. |
| `catalog.json` changes in an incompatible way. | Installed apps misread the data. | The version policy above: incompatible changes increment `schemaVersion`, and the app rejects versions it does not know. |
| The committed Pagefind index changes on every content build. | The repository grows by the size of the changed index files on each such push (tens of KB at about 50 listings). | Accepted at this size. If the repository becomes heavy, move the Pagefind run to Vercel and git-ignore `site/pagefind/`. Pagefind and Python versions are pinned. That unchanged content produces an unchanged index is an assumption, checked once by the Verification Plan's "build twice" step. |

## Alternatives Considered

Some alternatives come from `reviews/concepts_brief.md` ("Alternatives Weighed"); the rest are options not chosen in the drafting decisions listed under Open Questions. Only the ones relevant to steps 1, 2 and 2a are listed.

### Alternative A: Keep Flutter web as the website

*   **Pros**: Already exists; one codebase for the app and the web.
*   **Cons**:
    *   It serves one `index.html` for every URL, so every shared link shows the same preview.
    *   It downloads several MB before showing anything.
    *   Search engines cannot index its content.
*   **Reason for Rejection**: It cannot meet the main goal, a shared note link with its own preview.

### Alternative B: Jaspr (Dart static site generation)

*   **Pros**: Generates real per-page HTML; it is in Dart, so it could share the models with the app.
*   **Cons**: A second framework and build; a smaller community; the repo would need restructuring into a shared package plus two apps.
*   **Reason for Rejection**: More machinery than a handful of page templates need. It stays the fallback if the site needs more client-side behaviour than Pagefind and a `<details>` menu.

### Alternative C: A static-site framework (Pelican, django-distill/django-bakery, MkDocs, Lektor)

*   **Pros**: Ready-made structure and features (feeds, themes, CMS-style editing).
*   **Cons**:
    *   Pelican is built around Markdown articles, while this data is YAML entities.
    *   Django means running a whole project to produce a few pages.
    *   MkDocs and Lektor target documentation and CMS editing.
*   **Reason for Rejection**: Plain Jinja2 inside the build script fits the data with less to learn. Its syntax is close to Django templates, so moving to Django later costs little.

### Alternative D: Build on the host (Vercel or Cloudflare) on each push

*   **Pros**: No generated HTML in git; the site always matches the committed data.
*   **Cons**: The template code runs in the host's build environment, with versions the host chooses; failures are debugged through remote logs. (Today's `build.sh` already does this for Flutter, installing it on every build.)
*   **Reason for Rejection**: The owner chose local builds with no remote build for now.

### Alternative E: GitHub Actions runs the whole pipeline

*   **Pros**: The curator only edits YAML and pushes.
*   **Cons**:
    *   Most setup: workflows, a hosting API token as a secret, a bot committing to `main`, and headless Chrome in CI.
    *   A slow or blocking third-party website can break a deploy.
*   **Reason for Rejection**: The owner chose local builds. CI can be added later without changing the data or the templates.

### Alternative F: Keep the app on the legacy three files until step 3

*   **Pros**: No Flutter work in this phase, and any installed app keeps updating.
*   **Cons**: Two output formats from one build. They can drift without anyone noticing, and step 3 would carry the app migration on top of the taxonomy redo.
*   **Reason for Rejection**: There are no installs to protect (see Non-Functional Requirements, "Rollout"). The owner chose to switch the app to `catalog.json` now, which also removes the three-file fetch code before later steps build on it.

### Alternative G: Separate JSON files per entity (listings, series, events), each fetched and cached on its own

*   **Pros**: Small, independent files.
*   **Cons**: It multiplies the fetch and cache code, and it allows mixed snapshots, such as a note referring to a listing the app has not downloaded yet.
*   **Reason for Rejection**: One bundle gives one fetch, one cache key and a consistent snapshot. At about 50 listings the file stays small.

### Alternative H: URLs or generated hashes as IDs

*   **Pros**: URLs need no extra field; hashes can be generated automatically.
*   **Cons**: A URL change breaks every reference and every public page URL. Hashes are unreadable in YAML, diffs and page URLs.
*   **Reason for Rejection**: Curator-written slugs are readable, stable, and double as page URLs.

### Alternative I: Launch filters (all current categories and paths, or paths only)

*   **Pros**: Topic browsing from day one.
*   **Cons**:
    *   All categories would publish a taxonomy known to be poor, and filtered URLs would break when step 3 replaces it.
    *   Paths only would hide the 13 open-data listings that have no path.
*   **Reason for Rejection**: The owner chose search only until step 3. Bringing the new taxonomy into this document was also considered, and rejected to keep the first shareable link independent of the domain list.

### Alternative J: One shared `data/events.yaml`

*   **Pros**: Fewer files; matches the brief's "one file per entity kind until about 10 notes".
*   **Cons**: Notes are mostly prose, so one file grows long and each new note becomes an edit inside a large file.
*   **Reason for Rejection**: One file per note makes every drafted note a separate new file, which is easier to review and to revert.

### Alternative K: Load images, CSS and fonts from GitHub raw or a CDN

*   **Pros**: Nothing to copy into `site/`.
*   **Cons**:
    *   The site would depend on third parties for every page view.
    *   GitHub raw is not meant for serving websites.
    *   CDNs add requests that the no-cookie analytics promise would have to account for.
*   **Reason for Rejection**: Copying into `site/` adds the resized screenshots once (under 5 MB) and keeps the site self-contained.

### Alternative L: Move hosting to Cloudflare Pages

*   **Pros**: Free plan with no commercial-use restriction, and analytics without Vercel's monthly event cap.
*   **Cons**:
    *   A new project to set up.
    *   The existing `uradisad.vercel.app` URL would have to be kept alive as a redirect.
    *   Two providers to manage until Vercel is retired.
*   **Reason for Rejection**: The owner chose to stay on the already connected, live Vercel project. The brief had planned Cloudflare before the Vercel deployment was known.

### Alternative M: Firebase or Supabase for suggestions

*   **Pros**: Structured suggestions without email.
*   **Cons**: The project's first server, with spam and privacy exposure, for a problem that does not exist yet.
*   **Reason for Rejection**: Suggestions stay on email; a prefilled GitHub issue link is the next step if needed.

### Alternative N: Series as a field inside each event file

*   **Pros**: No `series.yaml` and no reference check while there is only one series.
*   **Cons**: The series description is copied into every ZGBit note, and moving to a separate file later means editing every event file.
*   **Reason for Rejection**: The owner chose the separate file.

## Open Questions

*   **Licence.** Which licence covers the curated content (descriptions, notes) and the code? Until it is chosen, the footer shows a copyright line ("© 2026 Marko Filipović") and no licence.
*   **Subdomain and name.** The public subdomain of `arilus.hr` depends on the app's name, which is deferred. Links shared on `uradisad.vercel.app` keep working after a subdomain is added, as long as the Vercel project serves both, but link previews already posted keep showing the old address. Settle the name before sharing the ZGBit #12 link.

### Resolved during drafting and review (2026-11-26)

*   **Build and deploy:** everything builds locally and the generated site is committed. The existing Vercel project serves the committed folder with no build step. Remote builds (CI) are deferred.
*   **Hosting:** stay on Vercel (`uradisad.vercel.app`, already live) instead of moving to Cloudflare Pages as the brief planned.
*   **App data:** the Android app switches now to a single `assets/catalog.json`.
*   **Site filters at launch:** search only. The website has no category or path filters until step 3 brings the new taxonomy. The app keeps its current filters.
*   **Pagefind output:** committed, with the repository growth accepted (see Risks).
*   **`seenAt` in the app:** not added until step 5.
*   **Series:** kept in `data/series.yaml`.
*   **Python environment:** one shared `scripts/.venv` for the build and the suggest scripts.

--------------------------------------------------------------------------------

## Non-Functional Requirements

*   **Privacy.** No cookies and no third-party requests besides Vercel Web Analytics; no personal data collected. The privacy page states this.
*   **Performance.** Pages are static HTML. The catalog page is readable before any JavaScript loads; Pagefind loads its index only when the search box is used. Shared images are at most 1200 px wide.
*   **Rollout and rollback.**
    *   The owner confirmed on 2026-11-26 that the app has no active installs and no published Play release; any internal-testing installs belong to the owner. The data format therefore changes in one step, and the legacy files are dropped on purpose.
    *   The site and the app feed roll back by reverting the commit; Vercel redeploys the previous `site/`.
    *   The first Vercel deploy without a build step is checked on a preview deployment (a pushed branch) before merging to `main`.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

The work is grouped in the order it should be done. Groups 3 and 5 land in the same commit, because Group 3 deletes the files the current app reads. Every other group leaves the repo in a working state on its own.

All commands below run from the repository root, except where a step says `cd scripts`.

### Group 1: Data contract and inputs

#### 1. `data/sources.yaml` (Modify)

*   **Type / Scope**: Curated data.
*   **Proposed Changes**:
    *   Add a unique `id` slug to all 44 listings, written by hand. A suggested slug is the title in lowercase, with č/ć→c, š→s, ž→z, đ→d, and every other non-alphanumeric run turned into one hyphen. The curator reviews every ID in the diff, because IDs become public URLs, and resolves collisions and empty slugs by choosing another ID.
    *   Rename `group` to `organizer`.
    *   Delete `language` and `description_source` from every entry.
    *   **Description audit (one time):** before item 26 deletes `assets/sources.json`, print (with a one-off Python command, not kept in the repo) the old and the curated description side by side for the 10 listings whose published text changes (see "Description rule"). For each, keep the curated text or copy the OG text into `description`.
    *   Add the new in-scope listings from ZGBit #12 (see item 4).

#### 2. `data/categories.json` (Create, moved from `assets/categories.json`)

*   **Type / Scope**: Curated data.
*   **Proposed Changes**: The same content, moved with `git mv`. It is a build input now, no longer an app asset: the app gets categories inside `catalog.json`.

#### 3. `data/series.yaml` (Create)

*   **Type / Scope**: Curated data.
*   **Proposed Changes**: A top-level `series:` list. The first entry is `zgbit`: title "ZG Bit – zagrebački tehnološki susreti", the Meetup group URL, and a 1–2 sentence description.

#### 4. `data/events/zgbit-12.yaml` (Create)

*   **Type / Scope**: Curated data, the pilot note.
*   **Proposed Changes**:
    *   Fields: `id: zgbit-12`, `series: zgbit`, `title`, `date`, `url` (the Meetup event), `summary`, and `listings`.
    *   The content is drafted with the content workflow from the curator's raw notes and reviewed by the curator.
    *   Default proposal for the curator to confirm in that review:
        *   ZaGreen, Mrežapoint and ZG LegalBot become catalog listings (entries added to item 1) and are referenced by `id`.
        *   BizRadar and the open-data cycling talk are inline `{title, url, blurb}` items.
    *   No `image` at first, so the first referenced listing's screenshot is used.

#### 5. `data/events/img/.gitkeep` (Create)

*   **Type / Scope**: Placeholder.
*   **Proposed Changes**: Keeps the note-image folder in git while no note has an image.

### Group 2: Python build

#### 6. `scripts/requirements.txt` (Create)

*   **Type / Scope**: Dependency pins for the shared `scripts/.venv`.
*   **Proposed Changes**: `jinja2`, `pyyaml`, `pillow`, `pytest` and `anthropic`, each pinned with `==` to the current release at implementation time.

#### 7. `scripts/suggest/.venv/` (Delete, untracked)

*   **Type / Scope**: Local environment.
*   **Proposed Changes**: Replaced by the shared `scripts/.venv`. The suggest scripts are run with `scripts/.venv/bin/python`.

#### 8. `scripts/package.json` and `scripts/package-lock.json` (Create)

*   **Type / Scope**: Node dependency pins.
*   **Proposed Changes**:
    *   `pagefind` as an exact-version dev dependency (the current 1.x release at implementation time, recorded in `package.json`), run with `npx --prefix scripts pagefind`.
    *   They live in `scripts/`, not the repo root, so Vercel does not detect a Node project and try to install it.
    *   `capture_screenshots.sh` keeps its own temporary Puppeteer install, unchanged.

#### 9. `scripts/catalog/__init__.py`, `model.py` (Create)

*   **Type / Scope**: Python package.
*   **Proposed Changes**: Plain dataclasses whose fields mirror the `catalog.json` shape in the Technical Plan:
    *   `Category` (`id`, `name_en`, `name_hr`, `description`);
    *   `Listing` (`id`, `url`, `title`, `description`, `image`, `image_og`, `site_name`, `categories`, `paths`, `by`, `organizer`, `type`, `region`, `socials`, `seen_at`);
    *   `Series` (`id`, `title`, `url`, `description`);
    *   `EventItem` (`listing_id` or `title` + `url`, and `blurb`);
    *   `Event` (`id`, `series`, `title`, `date`, `url`, `summary`, `image`, `items`, plus `source_file` for error messages);
    *   `Catalog` (lists of all of the above).

#### 10. `scripts/catalog/load.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `load(data_dir) -> Catalog`. It reads:
    *   `sources.yaml`;
    *   `series.yaml`;
    *   every `events/*.yaml`;
    *   `categories.json`;
    *   `og_metadata.json`.

    For each listing it looks up the OG cache entry by `url` and applies these rules:
    *   `title` and `description`: the curated value; the OG value only when the curated one is empty.
    *   `image`: the cache entry's `image` value as stored (e.g. `0630cc….jpg`), never recomputed. If the entry is missing, or `assets/screenshots/<image>` does not exist, `image` is `""`.
    *   `image_og` and `site_name`: copied from the cache entry, `""` if missing.

#### 11. `scripts/catalog/validate.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `validate(catalog) -> list[Error]`. It implements every rule in "Validation" (Technical Plan). Each `Error` carries the file, the entry ID or index, the field and a message. The build prints all errors, not just the first, and exits with code 1.

#### 12. `scripts/catalog/export.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `derive_seen_at(catalog)` fills `seen_at` on each listing. `write_catalog_json(catalog, path)` writes `assets/catalog.json` in the shape given in the Technical Plan, with `schemaVersion: 2`, a UTC `generatedAt`, stable ordering (listings in YAML order, events by date, newest first, then by `id`) and 2-space indentation, so diffs stay readable.

#### 13. `scripts/catalog/site.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `render_site(catalog, out_dir, site_url, site_name)`. It:
    *   empties `site/` except `.gitkeep` (and `pagefind/`, which the Pagefind step rewrites);
    *   renders every page in the URL table to `<path>/index.html`, following the page meta contract and components in the Technical Plan;
    *   copies `scripts/static/*` to `site/static/`;
    *   writes the resized screenshots to `site/img/` and note images to `site/img/events/` (sizes in "Images");
    *   copies the Plus Jakarta Sans files from `assets/fonts/` to `site/static/fonts/`;
    *   writes `404.html`;
    *   writes `sitemap.xml` and `robots.txt`;
    *   generates the icons and `site.webmanifest` as specified under "Icons".

    Dates are formatted in Croatian (e.g. "12. studenoga 2026.") with a 12-entry table of genitive month names, so there is no locale dependency. `SITE_URL` and `SITE_NAME` come from the environment and default to `https://uradisad.vercel.app` and `HR AKTIVIZAM`.

#### 14. `scripts/catalog/fingerprint.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `compute(repo_root, site_url, site_name) -> str`: a SHA-256 over the sorted relative paths and contents of the input list in "Build fingerprint and pre-push hook" (Technical Plan), plus the two setting values. `write()` saves it to `site/.build-fingerprint`, and `matches()` compares.

#### 15. `scripts/build.py` (Create)

*   **Type / Scope**: CLI entry point.
*   **Proposed Changes**: Resolves all paths from the repository root (the parent of its own folder), and runs every subprocess (including `npx --prefix scripts pagefind`) with the repository root as its working directory, so it works from any working directory.
    *   **Default:** load, validate (stop on errors), export JSON, render the site, run `npx --prefix scripts pagefind --site site`, write the fingerprint.
    *   **`--check`:** exit 0 if the fingerprint matches, else 1 with the message "Run scripts/update.sh (or build.py) before pushing."
    *   **`--serve`:** build, then serve `site/` on `localhost:8000`.
    *   **`--no-search`:** skip Pagefind, for quick template work. It does not write the fingerprint, so a push after it is refused.

#### 16. `scripts/templates/` (Create)

*   **Type / Scope**: Jinja2 templates.
*   **Proposed Changes**:
    *   `base.html`: `<html lang="hr">`, the `_meta.html` block, Pico and the site CSS, the icons and manifest links, the Vercel analytics script (`/_vercel/insights/script.js`, deferred), the skip link, the header with links to Katalog, Bilješke, O projektu and the suggest email (collapsing into a `<details>` menu below 576 px), and the footer described in the Technical Plan.
    *   `index.html`: `<div id="search">` with the Pagefind UI (`/pagefind/pagefind-ui.js` and `.css`, `showImages: false`), the "Iz bilježaka" block (latest 3, omitted when there are none), and all listing cards.
    *   `listing.html`: the listing detail with the "Viđeno na" section.
    *   `notes.html`: the archive, grouped by year, with "Još nema bilježaka." when empty.
    *   `note.html`: the series and date line ("ZG Bit · 12. studenoga 2026.", or the date alone without a series), summary, event link, and cards with blurbs. Inline items render as a link plus blurb.
    *   `privacy.html`: today's `web/privacy.html` text, ported into the base layout.
    *   `about.html`: the O projektu page. The text is drafted from the brief's Overview, then reviewed and edited by the curator.
    *   `404.html`.
    *   `_listing_card.html`, `_note_card.html`, `_meta.html`: partials.

    Listing and note pages carry `data-pagefind-body`; navigation and footer carry `data-pagefind-ignore`.

#### 17. `scripts/static/pico.min.css`, `scripts/static/site.css`, `scripts/static/og-default.png` (Create)

*   **Type / Scope**: Static assets.
*   **Proposed Changes**:
    *   Pico CSS v2, vendored; its version is in a header comment.
    *   `site.css` holds the brand colour `#2B4BEE` (from the app icon), the font-face for Plus Jakarta Sans, the card grid and the phone-width menu.
    *   `og-default.png` is a copy of `android/fastlane/metadata/android/hr/images/featureGraphic.png` (1024×500).

#### 18. `scripts/hooks/pre-push` (Create)

*   **Type / Scope**: Git hook (shell).
*   **Proposed Changes**:
    *   Changes to the repository root (`git rev-parse --show-toplevel`), then runs `scripts/.venv/bin/python scripts/build.py --check` and blocks the push on a mismatch.
    *   If the venv is missing, it prints the setup command and blocks.
    *   It is enabled with `git config core.hooksPath scripts/hooks`, as documented in CLAUDE.md.

#### 19. `pytest.ini` (Create, repo root)

*   **Type / Scope**: Test config.
*   **Proposed Changes**: `testpaths = scripts/tests` and `pythonpath = scripts`, so `import catalog` works when `pytest` runs from the repository root.

#### 20. `scripts/tests/test_validate.py`, `test_load.py`, `test_export.py`, `test_site.py`, `test_fingerprint.py`, `scripts/tests/fixtures/` (Create)

*   **Type / Scope**: pytest unit tests.
*   **Proposed Changes**:
    *   **Validation:** one test per rule (duplicate ID, malformed ID, duplicate URL, dangling series, dangling listing, item without ID or URL, listing twice in one event, bad date, unknown category, unknown path, missing image) asserting the file, ID and field in the error.
    *   **Load:** a curated description wins over OG; OG fills an empty description; `image` is copied from the cache, not recomputed; a missing screenshot gives `image: ""`.
    *   **Export:** the `catalog.json` shape, `schemaVersion`, `seenAt` derivation and ordering.
    *   **Site:**
        *   the expected files exist;
        *   the note page contains its own `og:title`, `og:description`, `og:type` `article`, an absolute `og:image` and `og:url`;
        *   with no notes, the home page has no "Iz bilježaka" block and `/biljeske/` still renders with "Još nema bilježaka.";
        *   the privacy and about pages exist;
        *   every page has a canonical link with an absolute URL;
        *   `sitemap.xml` lists every rendered `index.html` page and not `404.html`;
        *   the icon files and `site.webmanifest` exist with the expected sizes;
        *   published screenshots are 1200 px wide.
    *   **Fingerprint:** changing any file in the input list, or `SITE_URL`, changes the hash; changing `assets/catalog.json` or a file under `site/` does not.

#### 21. `scripts/update.sh` (Modify)

*   **Type / Scope**: Pipeline orchestration. It keeps changing into `scripts/` (lines 22–23), so the paths inside it are relative to `scripts/`.
*   **Proposed Changes**:
    *   The steps become: `./fetch_og_data.sh` → `./capture_screenshots.sh` → `.venv/bin/python build.py`.
    *   If `.venv` is missing, it creates it and installs `requirements.txt`; if `node_modules` is missing, it runs `npm ci`.
    *   The final message lists what to commit: `data/`, `assets/catalog.json`, `assets/screenshots/` and `site/`.
    *   The whole header comment is rewritten: the three steps, the one-time hook setup, and the suggest scripts run with `.venv/bin/python suggest/suggest_assignments.py` (needs `ANTHROPIC_API_KEY`). It no longer mentions `merge_sources.sh`, `update_descriptions.sh`, `description_source` or `pip install`.

#### 22. `scripts/merge_sources.sh`, `scripts/update_descriptions.sh` (Delete)

*   **Type / Scope**: Superseded scripts.
*   **Proposed Changes**: Replaced by `build.py`.

#### 23. `scripts/suggest/suggest_assignments.py`, `seed_paths.py`, `generate_feature_graphic.py` (Modify)

*   **Type / Scope**: Helper script.
*   **Proposed Changes**: `suggest_assignments.py` reads listings from `assets/catalog.json` and categories from `data/categories.json`. Match YAML entries by `id` instead of URL. No other behaviour change; it is rewritten in step 3 for the new taxonomy. It is committed together with Group 3, when `assets/catalog.json` first exists.

    In all three files, docstrings and messages are updated: run with `scripts/.venv/bin/python` (no `pip install`, no `scripts/suggest/.venv`), and "run merge_sources.sh" (`suggest_assignments.py:127`, `seed_paths.py:74`) becomes "run update.sh". `seed_paths.py` and `generate_feature_graphic.py` have no other change.

#### 24. `.gitignore` (Modify)

*   **Type / Scope**: Config.
*   **Proposed Changes**: Add `scripts/.venv/`, `scripts/node_modules/`, `__pycache__/` and `.pytest_cache/`. `site/` stays tracked (see "Build and deploy" under Open Questions).

### Group 3: Generated outputs (committed together with Group 5)

#### 25. `assets/catalog.json` (Create, generated)

*   **Type / Scope**: The app's data file.
*   **Proposed Changes**: Written by `build.py`; bundled in the app and fetched from GitHub raw.

#### 26. `assets/sources.json`, `assets/manifest.json` (Delete); `assets/categories.json` (moved, item 2)

*   **Type / Scope**: Superseded data files.
*   **Proposed Changes**: Their content now lives in `catalog.json`. Deleted only after the description audit in item 1.

#### 27. `site/.gitkeep` and `site/**` (Create, generated)

*   **Type / Scope**: The static website.
*   **Proposed Changes**: `site/.gitkeep` is created by hand so the folder exists before the first build. Everything else is written by `build.py` and Pagefind and served by Vercel.

### Group 4: Hosting

#### 28. `vercel.json` (Modify)

*   **Type / Scope**: Vercel config.
*   **Proposed Changes**:
    *   Set `framework: null`, an empty `buildCommand` and `installCommand`, and `outputDirectory: "site"`.
    *   Set `cleanUrls: true` and `trailingSlash: true`.
    *   Remove the catch-all rewrite to `/index.html`.
    *   Add a permanent redirect from `/privacy.html` to `/privatnost/`.

#### 29. `build.sh` (Delete)

*   **Type / Scope**: Vercel's old Flutter build script.
*   **Proposed Changes**: No longer used once `vercel.json` has no build command.

### Group 5: Android app

#### 30. `lib/data/activism_api.dart` (Modify) and `activism_api.g.dart` (regenerate)

*   **Type / Scope**: Retrofit client.
*   **Proposed Changes**: Replace the three endpoints with `@GET('/assets/catalog.json') Future<String> getCatalog()`, still returning plain text so the repository caches exactly what it received.

#### 31. `lib/data/source_repository.dart` (Modify)

*   **Type / Scope**: Repository.
*   **Proposed Changes**:
    *   One raw string, one cache key (`catalog.v2`), and one bundled asset (`assets/catalog.json`).
    *   A new `class UnsupportedSchemaException implements Exception` in this file, carrying the found and supported versions, and a constant `kSupportedSchemaVersion = 2`.
    *   Parsing reads the integer `schemaVersion`, then `generatedAt`, `categories` and `listings`. A missing or non-integer `schemaVersion` is a parse error. A value above `kSupportedSchemaVersion` throws `UnsupportedSchemaException`. `fetchRemote` treats it like a failed download (cached data stays, marked stale), and `loadLocal` treats it like a corrupt cache (falls back to the bundle).
    *   A missing `generatedAt` parses as `null`. The bundle-versus-cache rule is unchanged: the cache wins unless both timestamps exist and the bundle's is newer.
    *   After the first successful save under `catalog.v2`, it calls `remove` on `catalog.manifest`, `catalog.categories` and `catalog.sources`.

#### 32. `lib/data/data_manifest.dart` (Delete)

*   **Type / Scope**: Superseded model.
*   **Proposed Changes**: `generatedAt` is read from `catalog.json` directly.

#### 33. `lib/data/activism_source.dart` (Modify), with `activism_source.freezed.dart` and `activism_source.g.dart` (regenerate)

*   **Type / Scope**: Model.
*   **Proposed Changes**:
    *   Final fields: `id` (new, `@Default('')`), `image`, `title`, `description`, `link` (from `url`, unchanged), `categories`, `paths`, `by`, `organizer` (renamed from `group`), `type`, `region`, `socials`.
    *   `language` is removed. `seenAt` is not added; json_serializable ignores it in the JSON.
    *   Regenerate with `dart run build_runner build --delete-conflicting-outputs`.

#### 34. `lib/widgets/source_detail.dart` (Modify)

*   **Type / Scope**: Widget.
*   **Proposed Changes**: Show `organizer` instead of `group`, in its original case (no `toUpperCase()`), at lines 119–129.

#### 35. `lib/providers/sources_provider.dart` (Modify)

*   **Type / Scope**: Provider.
*   **Proposed Changes**: Update the comment at line 53 ("from the manifest") to say the timestamp comes from `catalog.json`. No logic change.

#### 36. `test/source_repository_test.dart` (Modify)

*   **Type / Scope**: Unit tests.
*   **Proposed Changes**:
    *   `FakeApi` implements `getCatalog()`.
    *   The fixtures build one `catalog.json` string.
    *   The existing cases are kept (bundle vs cache, remote saves, failed refresh marks stale). The "missing manifest" case is replaced by "missing `generatedAt` still loads".
    *   New cases:
        *   a higher `schemaVersion` from the remote keeps the cached data;
        *   a higher `schemaVersion` in the cache falls back to the bundle;
        *   old cache keys are removed after the first save.

#### 37. `pubspec.yaml` (Modify)

*   **Type / Scope**: Flutter config.
*   **Proposed Changes**: Replace the three data assets with `assets/catalog.json`. Set `flutter_launcher_icons` `web.generate: false`. The version is unchanged; the version bump belongs to step 6.

#### 38. `web/` (Delete: `index.html`, `manifest.json`, `favicon.png`, `icons/`, `privacy.html`)

*   **Type / Scope**: Flutter web platform.
*   **Proposed Changes**: Replaced by the static site. The privacy text is ported first (item 16).

#### 39. `lib/config.dart` (Modify)

*   **Type / Scope**: Config.
*   **Proposed Changes**: Remove the stale `TODO` on line 1; the repo URLs are already correct.

### Group 6: Documentation

#### 40. `CLAUDE.md` (Modify)

*   **Type / Scope**: Project documentation.
*   **Proposed Changes**: Rewrite the sections below. The fastlane section is unchanged.
    *   **Data Pipeline Scripts:** the new `update.sh` steps, the shared venv and npm setup, `build.py` and its flags, `pytest`, and the pre-push hook setup.
    *   **Architecture / data flow:** `data/*` → `assets/catalog.json` + `site/`, the entity kinds and IDs, the description rule, and `SourceRepository` reading one file.
    *   **Adding a new source:** add an `id`.
    *   **New "Adding an event note"** section: the content workflow in short.
    *   **New "Website"** section: Vercel, no build step, `SITE_URL` and `SITE_NAME`, analytics.

#### 41. `README.md` (Modify)

*   **Type / Scope**: Project documentation.
*   **Proposed Changes**: Mention the website URL and point to CLAUDE.md for the pipeline. Remove any description of Flutter web as the web version.

### Verification Plan

*   **Build:**
    *   `bash scripts/update.sh` finishes with no validation errors.
    *   `git status` shows the expected changes to `assets/catalog.json` and `site/`.
    *   Running the build twice in a row produces no diff, except `generatedAt` (this includes `site/pagefind/`).
    *   On a clone without `scripts/.venv`, the pre-push hook prints the setup command instead of a Python error.
*   **Python unit tests:** `scripts/.venv/bin/pytest` passes from the repository root.
*   **Flutter:**
    *   `dart run build_runner build --delete-conflicting-outputs` succeeds.
    *   `flutter analyze` reports no issues.
    *   `flutter test` passes.
*   **Pre-push hook:** edit a YAML file without rebuilding, then `git push` is refused; after rebuilding, it is allowed.
*   **Local site check (the curator's visual inspection):** with `build.py --serve`, open `/`, `/biljeske/`, `/biljeske/zgbit-12/`, one `/izvori/<id>/`, `/privatnost/` and `/o-projektu/`, and check that:
    *   typing "biciklisti" and "ZaGreen" into search each shows at least one result;
    *   every listing card on the note page opens its listing page, and that page's "Viđeno na" links back to the note;
    *   at a 375 px wide viewport (browser device mode), no page scrolls sideways and the header shows a single menu toggle that opens the links;
    *   the favicon shows in the browser tab;
    *   pressing Tab once after loading a page focuses the skip-to-content link.
*   **Vercel preview:**
    *   Push to a branch and confirm the preview deployment serves `site/` with no build step.
    *   `/privacy.html` redirects to `/privatnost/`, and `/biljeske/zgbit-12` redirects to `/biljeske/zgbit-12/`.
    *   Web Analytics records a visit.
    *   Optional: with the Vercel MCP connection, check the project settings and the deployment status.
*   **Link previews:**
    *   After merging, check `https://uradisad.vercel.app/biljeske/zgbit-12/` in an Open Graph debugger.
    *   Paste it into WhatsApp, Telegram and Signal, and confirm the title, summary and image are the note's own.
*   **Android app:**
    *   Run on a device.
    *   Confirm the catalog loads from the bundle offline, then refreshes from GitHub raw once `assets/catalog.json` is on `main`.
    *   Confirm the detail view shows the organizer.

--------------------------------------------------------------------------------

*Drafted with EGM*
