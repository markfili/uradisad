# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run the app
flutter run

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Get dependencies
flutter pub get

# Analyze code
flutter analyze
```

Flutter is pinned with fvm (`.fvmrc`): use `fvm flutter …`, change versions with `fvm use <ver>`, never `flutter upgrade`.

## Data Pipeline and Website

Curated data lives in `data/`; one command turns it into the app's data file and the static website. Design: `docs/designs/data-contract-and-static-site.md`.

```bash
cd scripts
bash update.sh   # fetch OG → screenshots → build.py (first run creates scripts/.venv and node_modules)
```

- **`scripts/fetch_og_data.sh`** — fetches Open Graph metadata for each `url` in `data/sources.yaml` into `data/og_metadata.json` (keyed by URL). Requires `yq`, `curl`, `jq`.
- **`scripts/capture_screenshots.sh`** — Puppeteer screenshots into `assets/screenshots/<md5>.jpg`. The filename is stored in the OG cache's `image` field (MD5 of the URL plus a trailing newline); never recompute it.
- **`scripts/build.py`** (Python, shared venv `scripts/.venv`, deps pinned in `scripts/requirements.txt`) — validates `data/`, writes `assets/catalog.json` and `site/`, runs Pagefind (pinned in `scripts/package.json`), writes `site/.build-fingerprint`. Paths resolve from the repo root, so it runs from anywhere.
  - `--serve` builds and serves `web_html/` at http://localhost:8000 (search needs a server, not `file://`).
  - `--no-search` skips Pagefind and the fingerprint (quick template work; a push afterwards is refused).
  - `--check` exits 1 if the fingerprint does not match the inputs.
- **Tests:** `scripts/.venv/bin/pytest` from the repo root (`pytest.ini` sets `pythonpath = scripts`).
- **Pre-push hook:** enable once per clone with `git config core.hooksPath scripts/hooks`; it refuses pushes whose `web_html/` is stale.

## Architecture

This is a Flutter app ("Uradi sad", Android) plus a static website, both generated from the same curated data — a directory of Croatian and EU open data, civic tech and activism resources.

**Data flow:**
- `data/sources.yaml` — listings (the code calls them sources). Each has a curator-written slug `id` (never changed once published; it is part of `/izvori/<id>/` URLs), `title`, `url`, `description`, `by`, `organizer`, `kind`, `region`, `domains`, `ways`, `socials`, `checked` (optional ISO date, set when the curator approves the listing).
- `data/series.yaml` — event series (e.g. `zgbit`); `data/events/<id>.yaml` — one event note per file (`listings` reference listing IDs with a `blurb`, or inline `{title, url, blurb}` items). Note images go in `data/events/img/`.
- `data/domains.yaml`, `data/ways.yaml`, `data/kinds.yaml`, `data/regions.yaml` — the vocabularies, one list each in display order. A listing has 1–2 `domains` and 1–2 `ways` (IDs), one `kind` and one `region`. `build.py` prints a warning for a domain or way used by fewer than 3 listings.
- **Description rule:** the curated `description`/`title` always wins; OG text fills only empty fields.
- `assets/catalog.json` — generated single data file (`schemaVersion` 3; `domains`, `ways`, `kinds`, `regions`, `listings` with derived `seenAt`, `series`, `events`). Incompatible format changes increment `schemaVersion`.
- `web_html/` — generated static website, committed; Vercel serves it with no build step.

**Key data models (`lib/data/`):**
- `ActivismSource` — one listing; `Vocabulary` — the domains, ways, kinds and regions.
- `SourceRepository` — stale-while-revalidate over one file: `loadLocal()` returns the cached `catalog.json` from `shared_preferences` (or the bundled `assets/catalog.json` when it is newer by `generatedAt`), `fetchRemote()` downloads it from GitHub raw; any `schemaVersion` other than the one the app reads is ignored.

**Adding a new source:** add an entry with a new `id` and `url` to `data/sources.yaml`, run `cd scripts && bash update.sh`, check with `build.py --serve`, commit `data/`, `assets/` and `web_html/`.

**Adding an event note:** paste the raw event notes into an LLM session to draft `data/events/<id>.yaml` (and any new listings), review and edit it, then run the build as above. Listings get "Viđeno na" back-links automatically.

## Website

- Hosted on the existing Vercel project (https://uradisad.vercel.app/); `vercel.json` has no build command and serves `web_html/` with clean URLs and trailing slashes.
- `SITE_URL` and `SITE_NAME` (environment, defaults `https://uradisad.vercel.app` and `Uradi sad`) feed canonical URLs and link previews; change them when the subdomain and name are settled.
- Cookie-free Vercel Web Analytics is enabled in the Vercel dashboard and loaded by `base.html`.
- The home page filters (way chips, Tema/Vrsta/Mjesto checkboxes, search, the "Želim …" headline) run in `scripts/static/filter.js`, served at `/static/filter.js`. The URL query holds the filter state (`zelim`, `tema`, `vrsta`, `mjesto`, `q`). Search uses the Pagefind JavaScript API, so Pagefind is no longer the only JavaScript on the site (apart from Vercel Analytics). Without JavaScript the page shows the full catalog and no controls.
- Templates: `scripts/templates/`; static files (vendored Pico CSS, `site.css`, `og-default.png`): `scripts/static/`.

## Publishing (Google Play)

Fastlane lives in `android/fastlane/`; run lanes from `android/`. Needs a Play service-account key at `~/.config/play/aktivizam.json` (or `PLAY_JSON_KEY=/path`); never commit it — the repo is public. Bump `version:` in `pubspec.yaml` first (Play rejects a reused version code).

```bash
cd android
fastlane android check_access      # verify the key works
fastlane android internal          # build + upload to internal testing
fastlane android promote           # internal → production, no rebuild
fastlane android production        # build + submit to production with listing text + notes (rollout:0.2 / draft:true)
fastlane android metadata          # push listing + images; needs a release on the track (version_code:N)
fastlane android fetch_metadata    # pull current listing into fastlane/metadata
```

Release signing uses `android/key.properties` (gitignored).

In-app updates (`lib/widgets/app_update_gate.dart`, Android release builds only): Play's update priority decides the flow — below 4 downloads in the background and offers a restart, 4–5 blocks with Play's immediate update. Set it with `priority:N` on the `internal`/`production` lanes. Only testable on a build installed from Play (e.g. internal testing track).
