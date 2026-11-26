# HR AKTIVIZAM: data contract, Python build and static website (steps 1–2a)

*   **Author:** Marko Filipović
*   **Status:** Draft
*   **Date:** 2026-11-26

--------------------------------------------------------------------------------

## Overview

HR AKTIVIZAM is a curated directory of Croatian and EU open data, civic tech and activism resources. Today it exists as a Flutter app (Android, plus a Flutter web build that isn't hosted anywhere). Its 44 listings are hand-curated in `data/sources.yaml`, turned into JSON by bash scripts, bundled with the app, and refreshed from GitHub raw.

This document covers the first three steps of the plan agreed in `concepts_brief.md`:

1. **Data contract.** Every listing gets a stable ID, and the generated data gets a schema version.
2. **Python build.** The merge step moves from bash/yq/jq to Python. It validates references and makes the curated description always win.
3. **Static website and first note.** The same build renders a static HTML site that replaces Flutter web: a catalog page, a page per listing, note pages and a privacy page. The first event note (ZGBit #12) is published, so its link can be shared.

The taxonomy redo, the content refresh, resources/`uses`, notes inside the Android app, and the Play relaunch (steps 3–6) are out of scope here and get their own documents.

## The Problem

**The curator's real workflow is copy-pasting lists.** After an event, the curator writes a text list of the projects presented there (names, links, descriptions) and pastes it into messaging-app channels. The text gets long, it's formatted differently in every app, it can't be updated once sent, and the context is lost: readers can't see what else is in the catalog or find related projects.

**The goal is to share one link instead.** Opening it should show a readable page about the event, with the related listings, and with a proper link preview (title, summary, image) in WhatsApp, Telegram, Signal or Viber.

**The current setup can't deliver that.**
*   **One page for every link.** The Flutter web build serves the same `index.html` for every URL, and messaging apps read meta tags from the HTML without running JavaScript. Every shared link would show the same bare preview. Today `web/index.html` has no Open Graph tags at all, only `<title>URADI SAD</title>`.
*   **The live web version is the Flutter build.** It is deployed on Vercel at `https://uradisad.vercel.app/` (`vercel.json` + `build.sh`: Vercel installs Flutter, runs `flutter build web`, and rewrites every path to `/index.html`). Every shared link therefore gets the same preview.
*   **No place for event context.** The data model has no entity for an event or its notes. The only "event" is `type: event` on 3 listings.
*   **Listings can't be referenced.** A note has to point at listings, but listings have no stable ID: the URL is the key everywhere (`lib/data/activism_source.dart:28-41`, `scripts/merge_sources.sh:43`). If a project changes its URL, every reference to it would break.
*   **Curated descriptions get overwritten.** The merge script lets each website's own Open Graph text win by default (`scripts/merge_sources.sh:65-76`). Only the 13 listings marked `description_source: editorial` show the curated description. The other 31 show the site's own marketing text, so anything written by the curator, including the descriptions a note relies on, can be overwritten on the next build.
*   **The bash merge can't take on joins and checks.** It makes one yq call per field per listing, and cross-entity joins, ID uniqueness and dangling-reference checks don't fit that stack.

*Correction (2026-11-26): an earlier version of this section said nothing was hosted. The Vercel deployment above is live.*

## Goals

*   **Shareable note page.** The ZGBit #12 note is live at a stable public URL. Pasting that URL into WhatsApp, Telegram and Signal shows a preview with the note's own title, summary and image.
*   **Stable IDs.** Every listing, event series and event has a unique, human-readable slug ID. Every reference between entities uses IDs, never URLs.
*   **Builds fail on bad data.** A duplicate ID, a reference to an ID that doesn't exist, or a missing required field stops the build with a message naming the file and entry.
*   **Curated text wins.** The curated description in YAML is always published; a site's Open Graph text is used only when a listing has no curated description.
*   **Versioned output.** The generated data carries a `schemaVersion`, so the app and the site can detect a format they don't understand.
*   **Static portal replaces Flutter web.** The site is plain HTML and CSS generated from the same YAML as the app. It has:
    *   a catalog page with search and the existing filters, plus a block with the latest 2–3 notes;
    *   a page per listing, with "Viđeno na" back-links to notes;
    *   a page per note;
    *   the privacy page at a stable URL (needed for the future Play listing);
    *   an "O projektu" (about) page explaining what the site is for and who it's for;
    *   the standard parts of a web page: canonical URLs, `sitemap.xml` and `robots.txt`, a favicon and web manifest, a mobile-friendly header menu, a skip-to-content link, and a footer with disclaimer, privacy, about and copyright.
*   **One command builds everything.** The command rebuilds both the app's data and the website. The site is served by the existing Vercel project at `https://uradisad.vercel.app/`, with cookie-free Vercel Web Analytics.
*   **The Android app keeps working** on the new data format, with no visible change in behaviour.

## Non-Goals

*   **Taxonomy and content.** No redo of categories or paths (data domains, ways to act, `kind`, the rotating "Želim …" headline) and no rewrite of existing descriptions. The site launches with the current categories and paths. That is step 3.
*   **Resources and links between listings.** No resource listings, `uses` references or technology tags (step 4).
*   **Notes in the Android app** (step 5). The app only has to keep reading its data.
*   **Release and naming.** No Play relaunch or store work (step 6), and no decision on the app's name.
*   **The subdomain.** No subdomain is attached yet. The site launches on `uradisad.vercel.app` (see Open Questions).
*   **No server code.** No backend, user accounts, comments or form handling. Suggestions stay on email.
*   **No feeds.** No news feed, RSS, calendar or upcoming-events listing.
*   **No automatic tagging.** No automated LLM pipeline. Note drafting stays a manual session that the curator reviews (see `concepts_brief.md`, "Content workflow").

## Open Questions

*   **Licence.** Which licence covers the curated content (descriptions, notes) and the code? Until it's chosen, the footer shows a copyright line ("© 2026 Marko Filipović") and no licence.
*   **Subdomain and name.** The public subdomain of `arilus.hr` depends on the app's name, which is deferred. Links shared on `uradisad.vercel.app` keep working after a subdomain is added, as long as the Vercel project serves both. But the address people see and bookmark changes, so settling the name before sharing the ZGBit #12 link is still preferable, though not required.

Resolved during drafting (2026-11-26):

*   **Build and deploy:** everything builds locally and the generated site is committed. The existing Vercel project serves the committed folder with no build step. Remote builds (CI) are deferred.
*   **Hosting:** stay on Vercel (`uradisad.vercel.app`, already live) instead of moving to Cloudflare Pages as the brief planned.
*   **App data:** the Android app switches now to a single `assets/catalog.json`.
*   **Site filters at launch:** search only. The website has no category or path filters until step 3 brings the new taxonomy. The app keeps its current filters.

## Critical User Journeys (CUJs)

### CUJ 1: Curator publishes a note after an event

*   **Given**: The curator has raw notes from an event (e.g. ZGBit #12) and a local checkout with the Python environment set up.
*   **When**: The curator drafts the note and any new listings with an LLM session (see `concepts_brief.md`, "Content workflow"), reviews them, saves them as YAML, runs the single build command, checks the result with the local preview, commits and pushes.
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
    *   If the downloaded file has a newer major `schemaVersion` than the app understands, the app keeps its current data and does not crash.

## Technical Plan (Architecture)

### Data flow

```text
                 curator edits
                      │
   data/sources.yaml  data/series.yaml  data/events/<id>.yaml
                      │
      ┌───────────────┴───────────────┐
      │ scripts/update.sh (one command)│
      └───────────────┬───────────────┘
                      │
   1. fetch_og_data.sh ───────► data/og_metadata.json        (bash, unchanged, keyed by URL)
   2. capture_screenshots.sh ─► assets/screenshots/<md5>.png (bash, unchanged)
   3. build.py  (Python)
        load YAML + OG cache
        validate (IDs, references, required fields)
        resolve descriptions (curated wins)
        derive back-links (listing → notes)
        ├──► assets/catalog.json          → bundled in the app + fetched from GitHub raw
        └──► site/  (Jinja2 → HTML)       → committed, served by Vercel
   4. pagefind --site site ───► site/pagefind/  (search index)
   5. write site/.build-fingerprint

   git push ──► pre-push hook: fingerprint matches inputs? ──no──► push refused
                      │yes
                      ▼
   GitHub (main) ──► Vercel serves site/              (no build step)
                └──► app fetches assets/catalog.json via raw.githubusercontent.com
```

### Entities and files

There are three entity kinds, each in its own place under `data/`. Every entity has an `id`: a lowercase slug of letters, digits and hyphens (`^[a-z0-9]+(-[a-z0-9]+)*$`), written by the curator and never changed once published, because it is part of public URLs.

*   **Listing** (`data/sources.yaml`, the existing file). It gains `id`, `group` is renamed `organizer`, and `language` and `description_source` are removed. `url` stays as the listing's link, and still keys the OG and screenshot caches.
*   **Series** (`data/series.yaml`, new). A recurring event: `id`, `title`, `url`, `description`. Example: `zgbit`.
*   **Event / note** (`data/events/<id>.yaml`, one file per note, new): `id`, `series` (optional series ID), `title`, `date`, `url` (the event page, e.g. Meetup), `summary`, an optional `image` (a file under `data/events/img/`), and `listings`. `listings` is an ordered list of `{id, blurb}` and may also hold `{title, url, blurb}` items for out-of-scope projects that mention a link but aren't catalog listings.

One file per note was chosen over one shared `events.yaml`: a note is mostly prose, and the content workflow produces "one new file per event", so each draft becomes a separate, easy-to-review diff.

### Validation (the build fails on any of these)

*   An `id` is missing, malformed, or used twice within its entity kind.
*   An event's `series`, or a `listings[].id`, refers to an ID that doesn't exist.
*   A `listings[]` item has neither an `id` nor both `title` and `url`.
*   An event's `date` is not a valid ISO date.
*   A listing's category ID is not in `assets/categories.json`.
*   An event's `image` file is missing.

Each error names the file, the entry's `id` (or position), and the field.

### Description rule

The listing's curated `description` from YAML is always used. The OG description from `data/og_metadata.json` is used only when the curated one is empty. The same rule applies to `title`. This replaces the per-entry `description_source` switch and `scripts/update_descriptions.sh`.

### `assets/catalog.json` (the app's single data file)

```text
{
  "schemaVersion": 2,               // major version; the app rejects a higher major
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

*   `seenAt` is derived by the build: the IDs of the events that mention the listing.
*   The app ignores `series` and `events` in this phase. They are included so step 5 needs no format change.
*   `schemaVersion` starts at 2, because the three separate files count as version 1.
*   `manifest.json`, `sources.json` and `categories.json` are removed; their content now lives in `catalog.json`.

### Static website

Rendered by `build.py` with Jinja2 into `site/`. Pages (Croatian paths):

| URL | Page | Notes |
| --- | --- | --- |
| `/` | Catalog | Search box (Pagefind) and all listing cards. An "Iz bilježaka" block with the latest 2–3 notes, hidden when there are none. No filters (decision 3). |
| `/izvori/<id>/` | Listing | Title, screenshot, description, link out, organizer, "Viđeno na" links to notes. |
| `/biljeske/` | Notes archive | All notes, newest first, grouped by year. |
| `/biljeske/<id>/` | Note | Series and date line, summary, link to the event page, listing cards with blurbs. |
| `/privatnost/` | Privacy | Content from today's `web/privacy.html`, ported into the site template. |
| `/o-projektu/` | About | What the site is, who it's for (civic hackers looking for data; citizens wanting to get involved), how listings are chosen, how to suggest one, and the non-government-affiliation disclaimer. |
| `/sitemap.xml`, `/robots.txt` | For search engines | The sitemap lists every page with absolute URLs from `SITE_URL`. `robots.txt` allows all and points to the sitemap. |

*   **Link previews.** Every page has `<title>`, `<meta name="description">`, and Open Graph and Twitter Card tags (`og:title`, `og:description`, `og:image`, `og:url`, `og:type`). These need absolute URLs, so the site's base URL comes from one setting (`SITE_URL`). It starts as `https://uradisad.vercel.app` and changes once, to the subdomain.
  *   A note's `og:image` is its own `image` if given, otherwise the screenshot of its first listing, otherwise a default site image.
  *   A listing's `og:image` is its screenshot.
*   **Canonical URLs.** Every page has `<link rel="canonical">` built from `SITE_URL`. Once the subdomain is added next to `uradisad.vercel.app`, search engines then treat the subdomain as the main address.
*   **Page structure.** `base.html` has a skip-to-content link, `<header>`/`<nav>`/`<main>`/`<footer>` landmarks, and a header menu that collapses at phone width using a `<details>` element (no JavaScript). Dark mode follows the system setting through Pico; there's no toggle.
*   **Footer.** The non-government-affiliation disclaimer, links to O projektu, Privatnost and the suggest email, and the copyright line (see Open Questions, "Licence").
*   **Icons.** A favicon (32 px), an Apple touch icon (180 px) and web-manifest icons (192 and 512 px) are resized from `assets/icon/icon.png`, plus `site.webmanifest` with the name, the theme colour `#2B4BEE` and the icons. They replace the icons in `web/`, which is deleted.
*   **Assets.** Screenshots are copied into `site/img/`. Git stores identical files once, so the repo doesn't grow by their size. The CSS is a vendored copy of Pico CSS plus a small `site.css`. The font is the bundled Plus Jakarta Sans from `assets/fonts/`. Nothing loads from a third-party CDN.
*   **Search.** Pagefind indexes listing and note pages. Its default UI is mounted on the home page; it is the only JavaScript on the site, plus the Vercel Web Analytics script.
*   **Redirects and 404.** `vercel.json` maps `/privacy.html` to `/privatnost/` with a permanent redirect, and turns on `cleanUrls`/`trailingSlash` so `/biljeske/<id>/` resolves to its `index.html`. `site/404.html` is a plain not-found page.

### Build fingerprint and pre-push hook

*   `build.py` hashes every input (the YAML files under `data/`, `data/og_metadata.json`, note images, templates, static files and `assets/categories.json`) and writes the hash to `site/.build-fingerprint`.
*   `scripts/hooks/pre-push` recomputes the hash with the same code path (`build.py --check`) and refuses the push if it differs, telling the curator to run the build.
*   The hook is enabled once per clone with `git config core.hooksPath scripts/hooks`.

### Local preview

`build.py --serve` builds, then serves `site/` at `http://localhost:8000` with Python's built-in HTTP server. Pagefind search doesn't work from `file://`, so a local server is required.

### Hosting

*   **Vercel:** the existing project stays connected to the GitHub repo. `vercel.json` changes so there is no build command, no install command, `site` is the output directory, and the catch-all rewrite to `/index.html` is removed. `build.sh` is deleted. Vercel redeploys on every push to `main`.
*   **Web Analytics:** Vercel Web Analytics, enabled in the project dashboard and loaded by its script tag in the base template (cookie-free, no banner). The free Hobby plan caps analytics events per month and is for non-commercial use only. Both are acceptable now; revisit if traffic grows or the project ever takes donations.
*   **Domain:** the subdomain is attached later with one CNAME record at the current DNS provider (Open Questions).

### Android app changes

*   `ActivismApi` drops its three endpoints in favour of one, `GET /assets/catalog.json`.
*   `SourceRepository` caches one string under one key. It loads the bundled `assets/catalog.json` and compares `generatedAt` to choose between bundle and cache, as it does today.
*   Parsing checks `schemaVersion`. A higher major than the app supports is treated like a failed download, so the app keeps its current data.
*   `ActivismSource` gains `id` and `seenAt`, renames `group` to `organizer`, and drops `language`. The detail view shows `organizer` as plain text, not as an uppercase slug.
*   The `Catalog` class and the UI are otherwise unchanged.
*   The Flutter web platform (`web/`) is removed, since the static site replaces it.

### Python environment

*   Python 3 with `jinja2` and `pyyaml`, pinned in `scripts/requirements.txt`, installed into a git-ignored `scripts/.venv`.
*   Pagefind runs through `npx` with a pinned version. Node is already needed for the screenshots.

## Alternatives Considered

Some alternatives come from `concepts_brief.md` ("Alternatives Weighed"); the rest are the options not chosen in the three drafting decisions. Only the ones relevant to steps 1–2a are listed.

### Alternative A: Keep Flutter web as the website

*   **Pros**: Already exists; one codebase for the app and the web.
*   **Cons**:
    *   It serves one `index.html` for every URL, so every shared link shows the same preview.
    *   It downloads several MB before showing anything.
    *   Search engines can't index its content.
*   **Reason for Rejection**: It cannot meet the main goal, a shared note link with its own preview.

### Alternative B: Jaspr (Dart static site generation)

*   **Pros**: Generates real per-page HTML; it's in Dart, so it could share the models with the app.
*   **Cons**: A second framework and build; a smaller community; the repo would need restructuring into a shared package plus two apps.
*   **Reason for Rejection**: More machinery than a handful of page templates need. It stays the fallback if the site's JavaScript grows into a real obstacle.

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

*   **Pros**: No Flutter work in this phase.
*   **Cons**: Two output formats from one build. They can drift without anyone noticing, and step 3 would carry the app migration on top of the taxonomy redo.
*   **Reason for Rejection**: The owner chose to switch the app to `catalog.json` now, which also removes the three-file fetch code before later steps build on it.

### Alternative G: Separate JSON files per entity (listings, series, events), each fetched and cached on its own

*   **Pros**: Small, independent files.
*   **Cons**: It multiplies the fetch and cache code, and it allows mixed snapshots, such as a note referring to a listing the app hasn't downloaded yet.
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
    *   GitHub raw isn't meant for serving websites.
    *   CDNs add requests that the no-cookie analytics promise would have to account for.
*   **Reason for Rejection**: Copying into `site/` costs nothing in repository size, because git stores identical files once, and the site stays self-contained.

### Alternative L: Move hosting to Cloudflare Pages

*   **Pros**: Free plan with no commercial-use restriction, and analytics with no event cap (as far as known).
*   **Cons**:
    *   A new project to set up.
    *   The existing `uradisad.vercel.app` URL would have to be kept alive as a redirect.
    *   Two providers to manage until Vercel is retired.
*   **Reason for Rejection**: The owner chose to stay on the already connected, live Vercel project. The brief had planned Cloudflare before the Vercel deployment was known.

### Alternative M: Firebase or Supabase for suggestions

*   **Pros**: Structured suggestions without email.
*   **Cons**: The project's first server, with spam and privacy exposure, for a problem that doesn't exist yet.
*   **Reason for Rejection**: Suggestions stay on email; a prefilled GitHub issue link is the next step if needed.

--------------------------------------------------------------------------------

## Non-Functional Requirements

*   **Privacy.** No cookies and no third-party requests besides Vercel Web Analytics; no personal data collected. The privacy page states this.
*   **Performance.** Pages are static HTML. The catalog page should be readable before any JavaScript loads; Pagefind loads its index only when the search box is used.
*   **Rollout and rollback.**
    *   There are no active app installs, so the data format changes in one step, with no legacy files.
    *   The site rolls back by reverting the commit; Vercel redeploys the previous `site/`.
    *   The first Vercel deploy without a build step should be checked on a preview deployment (a pushed branch) before merging to `main`.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

The work is grouped in the order it should be done. Each group leaves the repo in a working state.

### Group 1: Data contract and inputs

#### 1. `data/sources.yaml` (Modify)

*   **Type / Scope**: Curated data.
*   **Proposed Changes**:
    *   Add a unique `id` slug to all 44 listings. Proposals are generated from the title (lowercase, Croatian letters transliterated: č/ć→c, š→s, ž→z, đ→d; other characters become hyphens). The curator reviews them, because IDs become public URLs.
    *   Rename `group` to `organizer`.
    *   Delete `language` and `description_source` from every entry.
    *   Add the new in-scope listings from ZGBit #12 (see item 4).

#### 2. `data/categories.json` (Create, moved from `assets/categories.json`)

*   **Type / Scope**: Curated data.
*   **Proposed Changes**: The same content, moved with `git mv`. It's a build input now, no longer an app asset: the app gets categories inside `catalog.json`.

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
    *   No `image` at first, so the first listing's screenshot is used.

### Group 2: Python build

#### 5. `scripts/requirements.txt` (Create)

*   **Type / Scope**: Dependency pins.
*   **Proposed Changes**: `jinja2`, `pyyaml`, `pillow` (icon resizing; already used by `scripts/suggest/generate_feature_graphic.py`) and `pytest`, each pinned with `==` to the current release at implementation time.

#### 6. `scripts/package.json` and `scripts/package-lock.json` (Create)

*   **Type / Scope**: Node dependency pins.
*   **Proposed Changes**:
    *   `pagefind` as an exact-version dev dependency, run with `npx pagefind`.
    *   They live in `scripts/`, not the repo root, so Vercel doesn't detect a Node project and try to install it.
    *   `capture_screenshots.sh` keeps its own temporary Puppeteer install, unchanged.

#### 7. `scripts/catalog/__init__.py`, `model.py` (Create)

*   **Type / Scope**: Python package.
*   **Proposed Changes**: Plain dataclasses:
    *   `Listing`;
    *   `Series`;
    *   `Event`;
    *   `EventItem` (with `listing_id` or `title` + `url`, and `blurb`);
    *   `Catalog` (all of the above plus categories).

#### 8. `scripts/catalog/load.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `load(data_dir) -> Catalog`. It reads:
    *   `sources.yaml`;
    *   `series.yaml`;
    *   every `events/*.yaml`;
    *   `categories.json`;
    *   `og_metadata.json`.

    It applies the description and title rule (curated wins, OG fills empty fields only) and attaches `image` (the MD5 screenshot filename of the URL), `image_og` and `site_name` from the OG cache, as `merge_sources.sh` does today.

#### 9. `scripts/catalog/validate.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `validate(catalog) -> list[Error]`. It implements every rule in "Validation" (Technical Plan). Each `Error` carries the file, the entry ID or index, the field and a message. The build prints all errors, not just the first, and exits with code 1.

#### 10. `scripts/catalog/export.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `derive_seen_at(catalog)` fills `seenAt` on each listing. `write_catalog_json(catalog, path)` writes `assets/catalog.json` in the shape given in the Technical Plan, with `schemaVersion: 2`, a UTC `generatedAt`, stable ordering (listings in YAML order, events by date descending) and 2-space indentation, so diffs stay readable.

#### 11. `scripts/catalog/site.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `render_site(catalog, out_dir, site_url)`. It:
    *   empties `site/` except `.gitkeep`;
    *   renders every page in the URL table to `<path>/index.html`;
    *   copies `scripts/static/*` to `site/static/`;
    *   copies the screenshots used by listings to `site/img/` and note images to `site/img/events/`;
    *   copies the Plus Jakarta Sans files from `assets/fonts/` to `site/static/fonts/`;
    *   writes `404.html`;
    *   writes `sitemap.xml` and `robots.txt`;
    *   generates the icon sizes and `site.webmanifest` from `assets/icon/icon.png` with Pillow.

    Dates are formatted in Croatian (e.g. "12. studenoga 2026.") with a small month-name table, since there's no locale dependency. `SITE_URL` comes from the environment and defaults to `https://uradisad.vercel.app`.

#### 12. `scripts/catalog/fingerprint.py` (Create)

*   **Type / Scope**: Python module.
*   **Proposed Changes**: `compute(paths) -> str`, a SHA-256 over the sorted relative paths and contents of all inputs:
    *   `data/**`, excluding `url_mapping.txt`;
    *   `scripts/templates/**`;
    *   `scripts/static/**`;
    *   `scripts/catalog/**`.

    `write()` saves it to `site/.build-fingerprint`, and `matches()` compares.

#### 13. `scripts/build.py` (Create)

*   **Type / Scope**: CLI entry point.
*   **Proposed Changes**:
    *   **Default:** load, validate (stop on errors), export JSON, render the site, run `npx --prefix scripts pagefind --site site`, write the fingerprint.
    *   **`--check`:** exit 0 if the fingerprint matches, else 1 with the message "Run scripts/update.sh (or build.py) before pushing."
    *   **`--serve`:** build, then serve `site/` on `localhost:8000`.
    *   **`--no-search`:** skip Pagefind, for quick template work.

#### 14. `scripts/templates/` (Create)

*   **Type / Scope**: Jinja2 templates.
*   **Proposed Changes**:
    *   `base.html`: `<html lang="hr">`, the meta and Open Graph block, Pico and the site CSS, the Vercel analytics script (`/_vercel/insights/script.js`, deferred), the header with links to Katalog, Bilješke and the suggest email, and the footer with the non-government-affiliation disclaimer (as in the app) and a privacy link.
    *   `index.html`: the Pagefind search UI, the "Iz bilježaka" block (latest 3, hidden if there are none) and all listing cards.
    *   `listing.html`: the listing detail with "Viđeno na" links.
    *   `notes.html`: the archive, grouped by year.
    *   `note.html`: the series and date line, summary, event link, and cards with blurbs. Inline items render as a simple link plus blurb.
    *   `privacy.html`: today's `web/privacy.html` text, ported into the base layout.
    *   `about.html`: the O projektu page. The text is drafted from the brief's Overview, then reviewed and edited by the curator.
    *   `404.html`.
    *   `_listing_card.html`, `_note_card.html`, `_meta.html`: partials.

    Listing and note pages carry `data-pagefind-body`; navigation and footer carry `data-pagefind-ignore`.

#### 15. `scripts/static/pico.min.css`, `scripts/static/site.css`, `scripts/static/og-default.png` (Create)

*   **Type / Scope**: Static assets.
*   **Proposed Changes**:
    *   Pico CSS v2, vendored; its version is in a header comment.
    *   `site.css` holds the brand colour `#2B4BEE` (from the app icon), the font-face for Plus Jakarta Sans and the card grid.
    *   `og-default.png` is a copy of the Play feature graphic `android/fastlane/metadata/android/*/images/featureGraphic.png`.

#### 16. `scripts/hooks/pre-push` (Create)

*   **Type / Scope**: Git hook (shell).
*   **Proposed Changes**:
    *   Runs `scripts/.venv/bin/python scripts/build.py --check` and blocks the push on a mismatch.
    *   If the venv is missing, it prints the setup command and blocks.
    *   It's enabled with `git config core.hooksPath scripts/hooks`, as documented in CLAUDE.md.

#### 17. `scripts/tests/test_validate.py`, `test_load.py`, `test_export.py`, `test_site.py`, `scripts/tests/fixtures/` (Create)

*   **Type / Scope**: pytest unit tests.
*   **Proposed Changes**:
    *   **Validation:** one test per rule (duplicate ID, malformed ID, dangling series, dangling listing, item without ID or URL, bad date, unknown category, missing image) asserting the file, ID and field in the error.
    *   **Load:** a curated description wins over OG, and OG fills an empty description.
    *   **Export:** the `catalog.json` shape, `schemaVersion`, `seenAt` derivation and ordering.
    *   **Site:**
        *   the expected files exist;
        *   the note page contains its own `og:title`, `og:description`, an absolute `og:image` and `og:url`;
        *   the archive is hidden when there are no notes;
        *   the privacy and about pages exist;
        *   every page has a canonical link with an absolute URL;
        *   `sitemap.xml` lists every rendered page and nothing else;
        *   the icon files and `site.webmanifest` exist with the expected sizes.

#### 18. `scripts/update.sh` (Modify)

*   **Type / Scope**: Pipeline orchestration.
*   **Proposed Changes**:
    *   The steps become: fetch OG → screenshots → `scripts/.venv/bin/python scripts/build.py`.
    *   On first run it creates the venv and installs `requirements.txt`, then runs `npm ci --prefix scripts`.
    *   The final message lists what to commit: `data/`, `assets/catalog.json`, `assets/screenshots/` and `site/`.
    *   The comment block no longer mentions `merge_sources.sh`, `update_descriptions.sh` or `description_source`.

#### 19. `scripts/merge_sources.sh`, `scripts/update_descriptions.sh` (Delete)

*   **Type / Scope**: Superseded scripts.
*   **Proposed Changes**: Replaced by `build.py`.

#### 20. `scripts/suggest/suggest_assignments.py` (Modify)

*   **Type / Scope**: Helper script.
*   **Proposed Changes**: Read listings from `assets/catalog.json` and categories from `data/categories.json`. Match YAML entries by `id` instead of URL. No other behaviour change; it is rewritten in step 3 for the new taxonomy.

#### 21. `.gitignore` (Modify)

*   **Type / Scope**: Config.
*   **Proposed Changes**: Add `scripts/.venv/`, `scripts/node_modules/`, `__pycache__/` and `.pytest_cache/`. `site/` stays tracked (decision 1).

### Group 3: Generated outputs (committed)

#### 22. `assets/catalog.json` (Create, generated)

*   **Type / Scope**: The app's data file.
*   **Proposed Changes**: Written by `build.py`; bundled in the app and fetched from GitHub raw.

#### 23. `assets/sources.json`, `assets/manifest.json` (Delete); `assets/categories.json` (moved, item 2)

*   **Type / Scope**: Superseded data files.
*   **Proposed Changes**: Their content now lives in `catalog.json`.

#### 24. `site/**` (Create, generated)

*   **Type / Scope**: The static website.
*   **Proposed Changes**: Written by `build.py` and Pagefind; served by Vercel.

### Group 4: Hosting

#### 25. `vercel.json` (Modify)

*   **Type / Scope**: Vercel config.
*   **Proposed Changes**:
    *   Set `framework: null`, an empty `buildCommand` and `installCommand`, and `outputDirectory: "site"`.
    *   Set `cleanUrls: true` and `trailingSlash: true`.
    *   Remove the catch-all rewrite to `/index.html`.
    *   Add a permanent redirect from `/privacy.html` to `/privatnost/`.

#### 26. `build.sh` (Delete)

*   **Type / Scope**: Vercel's old Flutter build script.
*   **Proposed Changes**: No longer used once `vercel.json` has no build command.

### Group 5: Android app

#### 27. `lib/data/activism_api.dart` (Modify) and `activism_api.g.dart` (regenerate)

*   **Type / Scope**: Retrofit client.
*   **Proposed Changes**: Replace the three endpoints with `@GET('/assets/catalog.json') Future<String> getCatalog()`, still returning plain text so the repository caches exactly what it received.

#### 28. `lib/data/source_repository.dart` (Modify)

*   **Type / Scope**: Repository.
*   **Proposed Changes**:
    *   One raw string, one cache key (`catalog.v2`), and one bundled asset (`assets/catalog.json`).
    *   Old cache keys (`catalog.manifest`, `catalog.categories`, `catalog.sources`) are removed on first save.
    *   Parsing reads `schemaVersion`, `generatedAt`, `categories` and `listings`. A major `schemaVersion` above the supported constant (`2`) throws `UnsupportedSchemaException`, which `fetchRemote` treats like a failed download, and which `loadLocal` treats like a corrupt cache (falling back to the bundle).
    *   The bundle-versus-cache choice by `generatedAt` stays as it is.

#### 29. `lib/data/data_manifest.dart` (Delete)

*   **Type / Scope**: Superseded model.
*   **Proposed Changes**: `generatedAt` is read from `catalog.json` directly.

#### 30. `lib/data/activism_source.dart` (Modify), with `activism_source.freezed.dart` and `activism_source.g.dart` (regenerate)

*   **Type / Scope**: Model.
*   **Proposed Changes**:
    *   Add `@Default('') String id` and `@Default([]) List<String> seenAt`.
    *   Rename `group` to `organizer`.
    *   Remove `language`.
    *   Regenerate with `dart run build_runner build --delete-conflicting-outputs`.

#### 31. `lib/widgets/source_detail.dart` (Modify)

*   **Type / Scope**: Widget.
*   **Proposed Changes**: Show `organizer` instead of `group`, as written (no `toUpperCase()`), at lines 119–129.

#### 32. `lib/providers/sources_provider.dart` (Modify)

*   **Type / Scope**: Provider.
*   **Proposed Changes**: Update the comment at line 53 ("from the manifest") to say the timestamp comes from `catalog.json`. No logic change.

#### 33. `test/source_repository_test.dart` (Modify)

*   **Type / Scope**: Unit tests.
*   **Proposed Changes**:
    *   `FakeApi` implements `getCatalog()`.
    *   The fixtures build one `catalog.json` string.
    *   The existing cases are kept (bundle vs cache, remote saves, failed refresh marks stale). The "missing manifest" case is replaced by "missing `generatedAt` still loads".
    *   New cases:
        *   a higher `schemaVersion` from the remote keeps the cached data;
        *   a higher `schemaVersion` in the cache falls back to the bundle;
        *   old cache keys are cleared.

#### 34. `pubspec.yaml` (Modify)

*   **Type / Scope**: Flutter config.
*   **Proposed Changes**: Replace the three data assets with `assets/catalog.json`. Set `flutter_launcher_icons` `web.generate: false`. The version is left alone; the version bump belongs to step 6.

#### 35. `web/` (Delete: `index.html`, `manifest.json`, `favicon.png`, `icons/`, `privacy.html`)

*   **Type / Scope**: Flutter web platform.
*   **Proposed Changes**: Replaced by the static site. The privacy text is ported first (item 14).

#### 36. `lib/config.dart` (Modify)

*   **Type / Scope**: Config.
*   **Proposed Changes**: Remove the stale `TODO` on line 1; the repo URLs are already correct.

### Group 6: Documentation

#### 37. `CLAUDE.md` (Modify)

*   **Type / Scope**: Project documentation.
*   **Proposed Changes**: Rewrite the sections below. The fastlane section is unchanged.
    *   **Data Pipeline Scripts:** the new `update.sh` steps, the venv and npm setup, `build.py` and its flags, and the pre-push hook setup.
    *   **Architecture / data flow:** `data/*` → `assets/catalog.json` + `site/`, the entity kinds and IDs, the description rule, and `SourceRepository` reading one file.
    *   **Adding a new source:** add an `id`.
    *   **New "Adding an event note"** section: the content workflow in short.
    *   **New "Website"** section: Vercel, no build step, `SITE_URL`, analytics.

#### 38. `README.md` (Modify)

*   **Type / Scope**: Project documentation.
*   **Proposed Changes**: Mention the website URL and point to CLAUDE.md for the pipeline. Remove any description of Flutter web as the web version.

### Verification Plan

*   **Build:**
    *   `bash scripts/update.sh` finishes with no validation errors.
    *   `git status` shows the expected changes to `assets/catalog.json` and `site/`.
    *   Running the build twice in a row produces no diff, except `generatedAt`.
*   **Python unit tests:** `scripts/.venv/bin/pytest scripts/tests` passes.
*   **Flutter:**
    *   `dart run build_runner build --delete-conflicting-outputs` succeeds.
    *   `flutter analyze` reports no issues.
    *   `flutter test` passes.
*   **Pre-push hook:** edit a YAML file without rebuilding, then `git push` is refused; after rebuilding, it's allowed.
*   **Local site check (the curator's visual inspection):** with `build.py --serve`, open `/`, `/biljeske/`, `/biljeske/zgbit-12/`, one `/izvori/<id>/`, `/privatnost/` and `/o-projektu/`, and check that:
    *   search finds "biciklisti" and "ZaGreen";
    *   links between notes and listings work both ways;
    *   the layout works at phone width, including the collapsed header menu;
    *   the favicon shows in the browser tab;
    *   Tab from the top of the page reaches the skip-to-content link first.
*   **Vercel preview:**
    *   Push to a branch and confirm the preview deployment serves `site/` with no build step.
    *   `/privacy.html` redirects.
    *   Web Analytics records a visit.

    A Vercel connection (MCP) can be used here to check the dashboard settings and deployment status.
*   **Link previews:**
    *   After merging, check `https://uradisad.vercel.app/biljeske/zgbit-12/` in an Open Graph debugger.
    *   Paste it into WhatsApp, Telegram and Signal, and confirm the title, summary and image are the note's own.
*   **Android app:**
    *   Run on a device.
    *   Confirm the catalog loads from the bundle offline, then refreshes from GitHub raw once `assets/catalog.json` is on `main`.
    *   Confirm the detail view shows the organizer.

--------------------------------------------------------------------------------

*Drafted with EGM*
