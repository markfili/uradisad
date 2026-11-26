# HR AKTIVIZAM: taxonomy redo and content refresh (step 3)

*   **Author:** Marko Filipović
*   **Status:** Approved for implementation (2026-11-26)
*   **Date:** 2026-11-26
*   **Builds on:** [data-contract-and-static-site.md](data-contract-and-static-site.md) (steps 1, 2, 2a: done on branch `feature/static-site`). Earlier decisions: [reviews/concepts_brief.md](reviews/concepts_brief.md). Brainstorm result: [reviews/taxonomy_brainstorm_design.md](reviews/taxonomy_brainstorm_design.md) (approved 2026-11-26). Where this document differs from the brainstorm (renamed labels, search, the headline), this document is the source until S1.1. After S1.1 the YAML files in `data/` are the source for all vocabulary values.

--------------------------------------------------------------------------------

## Overview

HR AKTIVIZAM is a directory of Croatian and EU open data, civic tech and activism resources. It is published as an Android app and a static website, both built from the same curated files in `data/`.

This step replaces how the catalog is organised and rewrites every listing's description. The 25 categories and 5 paths become two independent filter families:

*   **data domains** (8 topics, such as "Novac i tvrtke"), for civic hackers looking for data on a subject;
*   **ways to act** (6, such as "Transparentnost"), for citizens looking for something to do.

`kind` (what the thing is) and `region` (Zagreb, Hrvatska, EU) become two more filters. The website, which today has search only, gets the same filters as the app.

The work ships in two stages:

1.  The new structure, with a first classification of all listings that the curator reviews as a diff.
2.  A content pass in eight batches: one per domain. In it, the curator reviews every listing's description and classification again, and new budget and procurement listings are added.

## The Problem

**The categories carry little signal.** An earlier AI session generated the 25 categories without curator review.

*   "information" is on 28 of 47 listings, and "open_data" is on 25. A filter that matches more than half the catalog does not narrow anything.
*   13 categories are used once or never. A filter that returns one listing leaves the user with nothing to compare.

**The paths mix two questions.** Of the five paths, "Pratim vlast" is an action, and the other four ("Okoliš i klima", "Grad u pokretu", "Digitalni aktivizam", "Prava i slobode") are topics. A user can't tell whether the row answers "what do I want to do?" or "what is it about?".

**The two audiences need different entry points.**

*   **Civic hackers** (the main audience) look for data on a subject. This is the curator's judgment from a research session on 2026-11-26 (open-data indexes, journalist surveys and data.gov.hr tag counts). The session's sources are not stored in the repository, so treat it as a judgment, not a measured result. It concluded that hackers want budgets, procurement, company registers and ownership, assets, election results and spatial data. The catalog has no listing for budgets or public procurement.
*   **Citizens** (the second audience) want something to do: find out, watch, ask, join, learn or build. Today only "Pratim vlast" speaks to them.

**The website has no filters.** The first version of the static site (steps 1–2a) has search only, because publishing this taxonomy as filters would have spread it further. Until the taxonomy is fixed, a visitor can only type a query.

**The descriptions are uneven.** Some are curated. Others are leftover marketing text or dated announcements ("prijave do …"). Reclassifying a listing and rewriting its description both require reading it, so stage 2 does them in one pass.

**The taxonomy is split between code and data.** The paths are hardcoded in `lib/data/activism_path.dart`, so changing a path needs an app release.

## Goals

*   **Two independent axes replace categories and paths:**
    *   8 data domains, 1–2 per listing (a listing with no domain is a validation error);
    *   6 ways to act, 1–2 per listing.
*   **`kind` replaces `type`**, and `region` becomes a visible place filter.
*   **The website gets filters** in the same layout as the app. A filtered view has its own URL, so it can be shared.
*   **Every domain value and every way holds at least 3 listings** when stage 2 ends. The build prints a warning for each value below 3, and the curator confirms that no warning is left (see the Verification Plan). Kinds and regions are exempt.
*   **Every listing has a description that follows the style rule** (see Technical Plan) and a `checked` date set when the curator approved it.
*   **The catalog gains listings for budgets and public procurement.**
*   **Every vocabulary is data under `data/`**, shipped in `catalog.json`. No taxonomy stays hardcoded in Dart, so a vocabulary change needs a data update, not an app release.

## Non-Goals

*   Resources and `uses` (step 4).
*   Notes in the app (step 5, built on branch `feature/app-notes`; this step starts only after it is merged, see Constraints).
*   The Play relaunch (step 6).
*   Technology tags.
*   A finer split of `tool` (26 listings).
*   Multi-language content. Everything user-facing stays Croatian.
*   A compatibility path for older app versions. The app has no installs, so the old format is dropped.

## Anti-Goals (failure even if it works)

*   **A taxonomy nobody checked, again.** Every assignment is reviewed by the curator before it gets a `checked` date.
*   **Filters that hide most of the catalog behind empty or near-empty values.**
*   **Motion that gets in the way:** a headline that rotates under reduced motion, a headline that changes under a finger or pointer, or chip labels that change while being read. The rotating headline is limited by the rules under Website › Headline behaviour.
*   **A website that is empty without JavaScript.** Without the script, the full catalog shows.

## Constraints

*   One curator, no backend. Everything is built locally and committed (see the step 1–2a design).
*   Nothing is pushed until steps 3–6 are all done.
*   **Hard gate: step 5 must be merged first.** Step 3 starts only when `feature/app-notes` is merged into `feature/static-site`, because both change the app's home screen and four Flutter files. At the time of writing the branch is two commits ahead (`08cd02b` notes in the app, `2a8b697` screenshot capture skips cached files). No S1.1 work, including the Python and data work, begins before the merge, because S1.1 is one commit (see the Detailed Implementation Plan).

## Critical User Journeys (CUJs)

### CUJ 1: A civic hacker looks for procurement data

*   **Given**: A developer opens the website on a laptop and wants data on public spending. The `novac` batch has added the public procurement portal (EOJN RH).
*   **When**: In the sidebar, they tick "Novac i tvrtke" under Tema and "Podaci" under Vrsta.
*   **Then**: The card grid shows only data listings in that domain, including the procurement portal. The URL becomes `/?tema=novac&vrsta=data`, and pasting it in a chat opens the same filtered view. Before the `novac` batch, the same journey works but shows no procurement listing.

### CUJ 2: A citizen wants to do something

*   **Given**: Someone opens the app on a phone with no idea where to start.
*   **When**: The headline reads "Želim pratiti odluke i novac" and they tap it. The rotation pauses as soon as the finger touches the headline, so the sentence they tap is the one that gets selected.
*   **Then**: The "Transparentnost" chip is selected and the list shows the listings whose ways include `watch`. The headline stays on that sentence. Tapping "Sve" clears the selection, and the rotation starts again from the first way.

### CUJ 3: Combining a way, a place and search

*   **Given**: A visitor on the website has selected the "Zajednica" chip.
*   **When**: They open "Filteri", tick "Zagreb" under Mjesto, and type "bicikl" in search.
*   **Then**: Only cards that match the way, the place and the query stay visible, in the same card grid. Clearing the query brings back all Zagreb listings with the way `join`.

### CUJ 4: Reduced motion

*   **Given**: The phone or browser has "remove animations" or "reduce motion" turned on.
*   **When**: The user opens the app or the website.
*   **Then**: The headline does not rotate, and there is no pause button. It shows the first-person sentence of the selected way, or of the first way in `ways.yaml` when none is selected ("Tražim informacije"). Tapping it selects the way it shows.

### CUJ 5: The curator approves a content batch

*   **Given**: Stage 1 has shipped, and a batch for domain `promet` has been drafted as one diff of `data/sources.yaml`.
*   **When**: The curator reviews the diff, edits two descriptions and accepts the rest.
*   **Then**: Each listing in the batch gets `checked: <date>`, the build passes, and the listing pages show "Provjereno: <date>".

## Technical Plan (Architecture)

### Terms

One concept has one name in this document. The code uses the ID column.

| Concept | Field / ID | UI label | URL parameter | Prose term |
|---|---|---|---|---|
| Data domain | `domains` | Tema | `tema` | domain |
| Way to act | `ways` | chip row, headline "Želim …" | `zelim` | way (its UI element is a chip) |
| What the thing is | `kind` | Vrsta | `vrsta` | kind |
| Place | `region` | Mjesto | `mjesto` | region |
| Search text | (none) | search box | `q` | query |

*   **Entry points** means the two ways into the catalog: the way chips and the topic filters.
*   **Voice** means one of the three stored phrasings of a way: `imperative` (listing pages), `first_person` (the static sentence under reduced motion) and `headline` (the part after "Želim " in the rotating headline).
*   **Verified** is the verb for the curator's check. `checked` is only the field name. A `checked` date means the curator approved the description and the classification of the listing on that day, and opened its link. The listing page shows it as "Provjereno: <date>".
*   **Primary domain** is the first domain in a listing's `domains` list.

### Data flow

The pipeline from steps 1–2a stays as it is. This step changes what flows through it.

```text
data/domains.yaml ─┐
data/ways.yaml    ─┤
data/kinds.yaml   ─┼─► load ─► validate ──► export ──► assets/catalog.json (v3) ──► Flutter app
data/regions.yaml ─┤             │  errors stop        │                             (bundled + GitHub raw)
data/sources.yaml ─┘             │  the build;         └─► render ─► site/ ─► Pagefind index
data/events/*.yaml ──────────────┘  warnings print            │
                                                               └─ index.html: cards with data-*
                                                                  attributes + static/filter.js
```

*   `data/categories.json` is deleted. `lib/data/activism_path.dart` and `lib/data/activitsm_categories.dart` are deleted.
*   The build fingerprint already covers everything under `data/` and `scripts/static/`, so the new vocabulary files and the filter script need no fingerprint change.

### Vocabulary files

Each file holds one list, in display order. The order of a file is the order of its chips and checkboxes in the app and on the website. All values are in [Appendix A](#appendix-a-vocabulary-values).

| File | Fields per entry | Example |
|---|---|---|
| `data/domains.yaml` | `id`, `name`, `description`, `dcat` (list of DCAT-AP theme codes) | `{id: novac, name: Novac i tvrtke, description: …, dcat: [ECON]}` |
| `data/ways.yaml` | `id`, `chip`, `imperative`, `first_person`, `headline` | `{id: watch, chip: Transparentnost, imperative: Prati odluke i novac, first_person: Pratim odluke i novac, headline: pratiti odluke i novac}` |
| `data/kinds.yaml` | `id`, `name` | `{id: data, name: Podaci}` |
| `data/regions.yaml` | `id`, `name` | `{id: zagreb, name: Zagreb}` |

The files hold 8 domains, 6 ways, 5 kinds (`data`, `tool`, `organisation`, `community`, `reading`) and 3 regions (`zagreb`, `croatia`, `eu`).

**`dcat` and `description` are exported on purpose.** [DCAT-AP](https://op.europa.eu/en/web/eu-vocabularies/dcat-ap) is the EU application profile for describing public-sector data catalogues, and its theme codes (`ECON`, `GOVE` and so on) are the EU's standard topic list. No screen in this step shows `dcat` or the domain `description`. They are exported and modelled in Dart (decision of the curator) so that future consumers can use them without a schema change: an API for the catalog, a DCAT-AP export for data.gov.hr, and tooltips. The 8 domain descriptions are drafted in Appendix A and edited at the S1.1 curator gate.

**Cross-topic listings.** A listing that covers every topic, such as the national open data portal, gets its closest one or two domains (see Alternative A8).

### Listing fields in `data/sources.yaml`

| Field | Rule | Replaces |
|---|---|---|
| `domains` | list of 1–2 domain IDs. | `categories`, and the topic paths |
| `ways` | list of 1–2 way IDs | `paths` |
| `kind` | one kind ID, required | `type` |
| `region` | one region ID, now required | (was optional) |
| `checked` | ISO date, optional in stage 1, set when the curator approves the listing in a stage 2 batch | new |

`categories`, `paths` and `type` are removed from every listing in stage 1. A listing that still has one of them fails validation, so a stray old field cannot survive the migration unnoticed.

**Which kind.** `organisation` is a registered body (association, institution, company). `community` is an informal group or initiative with no legal body of its own, such as Code for Croatia. If in doubt, the curator decides at the gate.

### Description style rule

One sentence, timeless, with no dates and no marketing wording. It says what the listing is and what you can do with it. Curated text always wins over OG text; the build already enforces that. The build does not check the rule. The curator checks it in each batch review.

### Validation

`validate` today returns a list of errors, and any error stops the build. Its `Error` has the fields `file`, `ref`, `field` and `message` (`scripts/catalog/validate.py`). This step adds a second list, **warnings**, of the same type. `build.py` prints them but they do not stop the build.

**Errors:**

*   **Vocabulary files:**
    *   a missing top-level key, a key that is not a list, or an empty list;
    *   an entry that is not a mapping;
    *   a missing, malformed or duplicate `id`;
    *   an empty required field.
*   **Listings:**
    *   an unknown domain, way, kind or region ID;
    *   `domains` or `ways` that is not a list (for example `domains: novac`), or contains the same ID twice;
    *   `kind` or `region` that is not a string;
    *   no domain, or more than 2 domains;
    *   no way, or more than 2 ways;
    *   a missing `kind` or `region`;
    *   a `checked` value that is not an ISO date;
    *   any of the removed fields `categories`, `paths` or `type`.

**Warnings:**

*   A domain value or a way used by fewer than 3 listings. The warning names the value and its count. Kinds and regions are not checked, because a region such as `eu` has no neighbour to merge into and a kind such as `reading` may stay small.

**Output order.** `build.py` prints errors and stops, or prints each warning as `WARNING <file>: <ref>: <field>: <message>` to stderr and then `N warning(s).`, and then renders and prints `Rendered N listings, M notes.` The warning message is `used by N listing(s); minimum 3`.

Stage 1 may ship with warnings. By the end of stage 2 the build prints none.

### `catalog.json` version 3

```text
{
  schemaVersion: 3,
  generatedAt,
  domains:  [{id, name, description, dcat: [..]}],
  ways:     [{id, chip, imperative, firstPerson, headline}],
  kinds:    [{id, name}],
  regions:  [{id, name}],
  listings: [{id, url, title, description, image, image_og, site_name,
              domains: [..], ways: [..], kind, region,
              checked?, by?, organizer?, socials?, seenAt: [..]}],
  series:   [..],   // unchanged
  events:   [..]    // unchanged
}
```

*   New keys are camelCase (`firstPerson`), like the existing `seenAt`. The existing `image_og` and `site_name` keep their names.
*   The top-level `categories` key is removed.

### Website

**Home page structure.** `index.html` gets a filter area above the notes block and the card grid. The build renders it from the vocabularies, so the website needs no second copy of the labels. The final order in `<main>` is:

1.  `<h1>` and the intro paragraph (unchanged).
2.  `<div id="filters" hidden data-pagefind-ignore>`: the headline with its pause button, the search input, the way chips and the filter toggle.
3.  `<div id="catalog-layout">`, the wrapper of the two-column layout, holding:
    *   `<aside id="filter-panel" hidden data-pagefind-ignore>`: three checkbox groups (Tema, Vrsta, Mjesto);
    *   `<div id="catalog-main">`: the result count, the empty state, the "Iz bilježaka" section and the card grid.

The existing `<div id="search">` and the Pagefind UI script are removed. Controls:

*   The headline: "Želim" plus a `<button id="want">`, and a small pause button next to it.
*   A search input `#q`, and a list of note hits under it.
*   One row of 7 way chips: "Sve" plus the 6 ways, as radio buttons styled as chips.
*   A toggle button "Filteri (n)". `n` is the number of ticked checkboxes in the three groups. The way chip and the query do not count.
    *   On phone the panel opens below the toggle.
    *   From 1024 px up, CSS places the panel in a sidebar left of the grid, and the toggle is hidden.

Every card in the grid carries its values as data attributes: `data-id`, `data-ways`, `data-domains` (space-separated), `data-kind` and `data-region`.

**Without JavaScript.** `#filters` and `#filter-panel` have the `hidden` attribute in the HTML, so a visitor without JavaScript sees the full catalog and no controls that do nothing. The script removes `hidden` from `#filters` when it starts, adds the class `js` to `#catalog-layout`, and on a phone leaves the panel hidden until the toggle is used.

**The filter script** (`scripts/static/filter.js`, served at `/static/filter.js`, loaded only on the home page):

1.  Reads the filter state from the URL query: `zelim` (one way ID), `tema`, `vrsta` and `mjesto` (comma-separated IDs), and `q`. IDs with no matching control are ignored. The values are only compared with known IDs and are never inserted as HTML.
2.  Sets the controls to match, and shows only the cards that pass:
    *   the selected way, if any, is in `data-ways`;
    *   for each group with ticked values, at least one ticked value matches the card (OR within a group);
    *   every group must pass (AND across groups);
    *   if the search box is not empty, the card is among the search matches.
3.  On every change, writes the state back to the URL with `history.replaceState`, so a filtered search can be shared.
4.  Updates the result count ("Prikazano N od M", in an element with `role="status"`) and, when no card is left, shows "Nema rezultata" with an "Očisti filtre" button. Both are in `role="status"` elements so a screen reader announces them. "Očisti filtre" clears the way, all ticked boxes and the query.

**Search.** The Pagefind default UI (`pagefind-ui.js`, `pagefind-ui.css`) is removed. The script uses Pagefind's JavaScript API.

*   **Decision (curator): keep the Pagefind API.** Search results are mapped to cards, and note hits go in a small list, so the home page search covers listings and notes in one box. The simpler alternative (W5 below) was weighed and not chosen.
*   **Request.** The script lazy-imports `/pagefind/pagefind.js`, calls `init()`, and calls `search(q)` 300 ms after the last keystroke. A query of 0 characters means no search (`hits = null`). For each of the first 100 results it calls `data()` and reads two fields: `url` and `meta.title`.
*   **Stale responses.** A counter is incremented on every request. A response is applied only if its counter is still the latest.
*   **Mapping a result to a listing.** The URL is first stripped of `#` and `?` parts and a trailing `index.html`. A URL that then matches `^/izvori/([a-z0-9-]+)/?$` is a listing, and capture group 1 is its ID, which joins the set of matches used in step 2 above. IDs that match no card are ignored. The site is served from the domain root, so there is no base path.
*   **Note hits.** A URL that starts with `/biljeske/` and has more than one path segment (for example `/biljeske/zgbit-12/`) is a note. It is listed as a link, with `meta.title` as the text, under the heading "Također u bilješkama" (at most 5). Other pages (`/o-projektu/`, `/privatnost/`) are ignored. A URL cannot be both a listing and a note.
*   **Failure.** If the import fails (a `--no-search` build, or the page opened as a file), the script disables `#q`, sets its placeholder to "Pretraga trenutno nije dostupna", ignores `q` in the URL, and the filters still work. If a single search throws, the same message shows and `hits` is `null`.
*   **Startup with `?q=`.** The first `apply` runs at once with `hits = null`. It runs again when the search response arrives.
*   **Accepted trade-off.** Pagefind matches whole-word prefixes in the full page text, including the note titles that a listing page mentions under "Viđeno na". The app matches a substring of title and description only. The same query can therefore return different listings on the website and in the app. This is accepted, because the app has no search index and the website's full-text search is the reason to keep Pagefind.

**Headline behaviour (website and app alike).** Decision (curator): the headline rotates. The rules below limit its cost.

*   **Text.** "Želim " plus one way's `headline` voice, in the order of `ways.yaml`. The "Želim " prefix is always there while the headline rotates or a way is selected. The `first_person` voice is a complete sentence and is shown without the prefix, under reduced motion only.
*   **Rotation.** It changes to the next way every 3 seconds.
*   **Pause on touch, hover and focus.** Rotation is paused while the pointer is over the headline, while it has keyboard focus, and from the moment a finger or mouse button goes down on it. A tap selects the sentence that was shown when the press began. A press that ends without a tap (pointer cancelled) lets the rotation continue.
*   **Selection stops it.** Activating the headline selects the way it shows, exactly like tapping that way's chip. Selecting a way through a chip stops it too. While a way is selected the headline shows that way. When "Sve" is selected, the rotation starts again at the first way, unless the pause button was used.
*   **Pause control.** A visible button next to the headline stops and restarts the rotation ("Zaustavi promjenu teksta" / "Nastavi promjenu teksta"). Its state is not stored. This is the control that WCAG 2.2.2 requires for moving content.
*   **Screen readers.** The rotating text has no live region. The button's accessible name is the shown sentence, and the way chips are the main accessible path.
*   **Reduced motion** (`prefers-reduced-motion: reduce` on the website, `MediaQuery.disableAnimationsOf` in the app). It never rotates, there is no pause button, and it shows the `first_person` voice of the selected way, or of the first way in `ways.yaml` when none is selected. Tapping it selects the way it shows.

**Listing pages.**

*   Each listing page shows its domains and ways as links to the filtered home page (`/?tema=novac`, `/?zelim=watch`), and its kind and region as plain text.
*   When the listing has a `checked` date, the page shows "Provjereno: <date>" in the Croatian date format the notes already use.

### App

**Model.**

*   `ActivismSource` replaces `categories`, `paths` and `type` with `domains` and `ways` (lists of IDs), plus `kind` and `region` (IDs). `region` changes from `String?` to `String` with the default `''`.
*   The listing stores IDs only. It no longer resolves labels while it is parsed, so the static `ActivismCategories` lookup is deleted. That lookup caused the "categories empty on first parse" bug fixed in step 2.
*   `Catalog` replaces its `categories` list with one `Vocabulary vocabulary` field. `Vocabulary` holds four lists:
    *   `domains`: `Domain {id, name, description, dcat}`;
    *   `ways`: `Way {id, chip, imperative, firstPerson, headline}`;
    *   `kinds` and `regions`: `VocabTerm {id, name}`.

    Widgets look up labels through `vocabularyProvider`.

**Repository.**

*   The app reads only `schemaVersion` 3. Any other version, older or newer, is rejected with `UnsupportedSchemaException`. The case this protects against: until the branch is pushed, the remote URL (GitHub raw, `main`) serves a version-2 catalog to an app that expects version 3. The existing fallbacks handle it. `fetchRemote` throws, and the caller keeps the data it already shows. `loadLocal` ignores a cached catalog it cannot read and falls back to the bundled one.
*   The cache key becomes `catalog.v3`, and `catalog.v2` joins the legacy keys that are removed after the first save.
*   The exception message and the docstrings in `source_repository.dart` that say "highest" and "newer" are reworded to "the version this app reads".
*   Until the branch is pushed, `main` has no v3 `catalog.json` and the app keeps its bundled copy, as it does today.

**Filter state** (`filter_provider.dart`):

*   `way`: one way ID, or none;
*   `domains`, `kinds` and `regions`: sets of IDs;
*   `searchQuery`: the search text (the existing name is kept, so `main.dart` needs no rename).

**Filter rules (the same as the website's).** The way must be in the listing's `ways`. Then each group with ticked values must match: OR within a group, AND across groups. Last, the query is matched in memory, case-insensitively, against title and description.

**Behaviour change from today.** Today the selected categories combine with AND, and selecting a path clears them. In the new version, values within a group combine with OR, and groups combine with AND. Selecting a way never clears the panel filters, and the panel never clears the way. `clearPanel` clears the three groups only. `clearAll` clears the way, the three groups and the query. No existing test covers the old rules.

**Widgets (layout L-A, defined under Filter layout in Alternatives Considered):**

| Element | Phone | Desktop (1024 px and up, the breakpoint `main.dart` already uses) |
|---|---|---|
| Headline | above search | above the search field, in the main column |
| Way chips | one horizontally scrolling row: "Sve" plus 6 | same row, wraps |
| Tema / Vrsta / Mjesto | "Filteri (n)" button opens a bottom sheet with three checkbox groups; changes apply at once | always visible in the left sidebar (no count button), which loses the paths and the category list |
| Cards and detail | show domain names and kind; category chips are removed | same |

The intended widget tree, top to bottom:

*   **Phone** (`_buildMobile`, a `Column`): `MobileHeader`, `DataFreshnessBanner` (kept), `WantHeadline`, `MobileSearchBar`, `WayChipRow` (padding 16 px horizontal, 8 px vertical), `MobileFilterButton`, a `Divider` (kept), then `Expanded(SourceGrid)` whose `header` is the step 5 `Column` of `NotesTeaser` and `DisclaimerNote`. The notes block therefore scrolls with the list, as in step 5.
*   **Desktop** (`_buildDesktop`, a `Row`): `DesktopSidebar` (disclaimer, suggest button and freshness banner as today, with `FilterPanel` in place of the paths and categories), and a main `Column`: `WantHeadline`, `DesktopHeader` (the search field plus the result count), `WayChipRow(wrap: true)`, then `Expanded(SourceGrid)` with the step 5 `NotesTeaser` as its `header`.

`FilterPanel`, `MobileFilterButton`, `WayChipRow` and `WantHeadline` are Riverpod consumer widgets. They read `filterProvider` and `vocabularyProvider` themselves, so no filter data is passed down by arguments. The bottom button "Prikaži (N)" reads `filteredSourcesProvider`. A domain chip in a card is highlighted with the existing `PillChip(label, selected, onTap)` API, `selected` being `filterProvider.domains.contains(id)`. The desktop result count and "Prikaži (N)" are wrapped in `Semantics(liveRegion: true)`.

### Content workflow (stage 2)

Stage 2 changes data only, not code. Each batch is one Claude Code session and one commit. The batch order, commit message and end conditions are in the Detailed Implementation Plan.

1.  **Select.** Take the listings whose primary domain (from stage 1) is the batch's domain value.
2.  **Draft.** For each listing, Claude:
    *   opens the listing's site;
    *   rewrites the description under the style rule;
    *   reviews `domains`, `ways`, `kind` and `region`;
    *   flags a listing that looks dead or out of scope (as ZG LegalBot is today), in the review, not in a chat note.

    The `novac` batch also drafts the new budget and procurement listings, starting from [reviews/step3_novac_candidates.md](reviews/step3_novac_candidates.md).
3.  **Review.** The curator reviews the batch as one `git diff` of `data/sources.yaml` and edits it in place. This is the second review of the classification, after the stage 1 gate.
4.  **Approve.** Each listing the curator accepts gets `checked: <date>`.
5.  **Build and commit.** `update.sh` runs, and the batch is committed.

A listing that moves to another domain during a batch is still checked in that batch, so no listing is skipped or checked twice. After the last batch, the warning list must be empty. A value with fewer than 3 listings is merged into its nearest neighbour: the value with the closest meaning, which the curator picks in the batch review. The merge edits a vocabulary file and the affected listings.

## Risks and Mitigations

*   **Step 5 is not merged.** Step 3 edits four files that step 5 also edits. Mitigation: the hard gate in Constraints, and the baseline in the Detailed Implementation Plan is re-read against the merged code before any edit.
*   **Renamed or merged vocabulary IDs break shared URLs** (`?tema=…`). Accepted, because nothing is published before step 6. After the first push, vocabulary IDs are not changed without a redirect note in the design.
*   **LLM drafting can put wrong text or wrong classifications into the catalog.** Mitigation: the curator reviews the full classification diff in stage 1 and each batch diff in stage 2, and only a reviewed listing gets `checked`.
*   **URL values reaching the page as HTML.** Mitigation: `filter.js` uses `q` and the `tema`, `vrsta`, `mjesto` and `zelim` values only to compare with known IDs or as search text, never as HTML.

## Alternatives Considered

Sources:

*   the "Alternatives Weighed" section of [concepts_brief.md](reviews/concepts_brief.md), for the taxonomy items;
*   the "Approaches considered" table and the brainstorm of 2026-11-26 in [reviews/taxonomy_brainstorm_design.md](reviews/taxonomy_brainstorm_design.md), for website filtering, the layout, events and staging.

### Taxonomy

#### A1: Keep categories and clean them up

*   **Pros**: Smallest change. No new filter concepts for users.
*   **Cons**: One list still mixes two audiences' questions. "information" and "open_data" would have to go anyway, and what is left is the topic half of the new design without the action half.
*   **Reason for rejection**: It fixes the counts but not the confusion between "what is it about?" and "what can I do?", which is the main problem.

#### A2: Adopt the 13 DCAT-AP themes directly as domains

*   **Pros**: An EU standard, so the labels match data.gov.hr and the EU portal.
*   **Cons**: GOVE would cover about 15 listings. There is no theme for geodata, business registers or civic-tech tools. Agriculture and satellite themes would stay empty here.
*   **Reason for rejection**: It fails the "at least 3 listings, no catch-all" anti-goal. The mapping is kept as stored data (`dcat` on each domain) instead.

#### A3: Civic Tech Field Guide topics as the domain axis

*   **Pros**: An existing, maintained taxonomy from the civic-tech field.
*   **Cons**: Its topics are broad and activism-oriented, not data subjects.
*   **Reason for rejection**: Hackers search by data subject (budgets, procurement, registers). Kept as inspiration only.

#### A4: One tag space with prefixes (`domain:`, `act:`, `tech:`)

*   **Pros**: One field and one validator. New axes cost nothing.
*   **Cons**: Validation can't enforce "1–2 ways" or "exactly one kind", and the UI must split the tags again.
*   **Reason for rejection**: It weakens validation and the filter UI for flexibility this catalog does not need.

#### A5: Derive ways (or paths) from domains

*   **Pros**: Less curation: one field implies the other.
*   **Cons**: A transport dataset can be for watching, requesting or building. The mapping is not a function.
*   **Reason for rejection**: The two axes are independent by design. Deriving one from the other is the reason the old paths mixed topics and actions.

#### A6: Keep `event` as a kind

*   **Pros**: Bajsanje, DEI 2026 and GONG školica stay as they are.
*   **Cons**: Event listings go out of date (sign-up dates, a year in the title). That breaks the timeless-description rule, and `event` would have 3 listings that shrink as events pass.
*   **Reason for rejection**: Events the curator attends are now notes (step 1–2a). The three event listings are removed or folded into their organisers (see item 6).

#### A7: Tags or `uses` as a third filter row

*   **Pros**: More entry points for hackers.
*   **Cons**: Three filter groups already sit behind one button, next to the way chips. A fourth group would make the filter panel too long for a phone sheet.
*   **Reason for rejection**: Rejected in the brief. Tags and `uses` are step 4, shown as chips on the detail page and found through search.

#### A8: Leave listings with no domain, or give them every domain

*   **Pros**: No extra value.
*   **Cons**: A listing with no domain never matches a ticked Tema box, so the national open data portal would vanish when any topic is ticked. Giving it every domain would make it appear under topics it does not belong to.
*   **Reason for rejection**: The owner first chose an explicit "Sve teme" value (`sve`). In the first classification every listing, the national open data portal included, turned out to have a real topic, so cross-topic listings get their closest one or two domains instead. No `sve` value exists, and a listing with no domain is a validation error.

### Website filtering

#### W1: Pagefind's built-in filters

*   **Pros**: No new code. Pagefind already indexes the site.
*   **Cons**: Results render as a search result list, not the card grid. Matching the app's layout needs a custom Pagefind UI anyway.
*   **Reason for rejection**: Its "no new code" advantage disappears once the layout has to match layout L-A.

#### W2: One static page per filter value (`/zelim/pratiti/`, `/tema/novac/`)

*   **Pros**: Works without JavaScript. Each page can be indexed and has its own link preview.
*   **Cons**:
    *   No combinations (topic plus place).
    *   About 20 extra pages to keep correct.
    *   A different layout from the app.
*   **Reason for rejection**: CUJ 1 and CUJ 3 need combined filters.

#### W3: Pure CSS (`:has()` with radio inputs)

*   **Pros**: No JavaScript.
*   **Cons**: One choice per group, no state in the URL, so filtered views can't be shared. Search could not narrow the same grid.
*   **Reason for rejection**: One choice per group and no shareable URL do not meet CUJ 1 and CUJ 3. The chosen script degrades to the full catalog, which covers the no-JavaScript case.

#### W4: Jaspr or Flutter web instead of a script

*   **Pros**: One language with the app.
*   **Cons**: Flutter web was already replaced for its size and missing per-page previews. Jaspr adds a second framework and a repo restructure.
*   **Reason for rejection**: Decided in step 1–2a. Jaspr stays the fallback if the website's JavaScript grows well beyond this one script.

#### W5: Search the cards in the page (substring of title and description), no Pagefind API on the home page

*   **Pros**: The same search rule as the app. No debounce, no stale-response guard, no result mapping and no note-hit list. The Pagefind default UI would stay only on `/biljeske/`, so Pagefind would remain the only third-party script.
*   **Cons**: Home-page search no longer finds text from notes. A visitor must go to `/biljeske/` for that.
*   **Reason for rejection**: The curator wants one search box that covers listings and notes. The cost is accepted: more script code, and search results that differ from the app (see Website › Search).

### Filter layout

Three layouts were compared in a mockup review. The mockup was a session artifact and is not stored in the repository, so this section is its record.

*   **L-A (chosen):** a headline and one row of way chips above the list, and the three topic, kind and place groups behind a "Filteri" button (phone) or in a sidebar (desktop).
*   **L-B:** two tabs.
*   **L-C:** four drop-down menus.

#### L-B: Two tabs ("Što mogu učiniti" / "Teme i podaci")

*   **Pros**: Each audience gets a full row of chips.
*   **Cons**: Users must understand tabs before filtering, and combining a way with a topic is hidden behind switching tabs.
*   **Reason for rejection**: Combined filters (CUJ 3) need both groups visible at once.

#### L-C: Four drop-down menus (Tema · Želim · Vrsta · Mjesto)

*   **Pros**: Familiar directory layout. All groups have equal weight.
*   **Cons**: Every choice takes two taps, and the options are invisible until a menu is opened.
*   **Reason for rejection**: Citizens, the audience the ways serve, need to see the choices without opening anything.

#### L-D: Rotating labels on the chips themselves

*   **Pros**: No separate headline.
*   **Cons**: Labels that change while being read break scanning, screen readers and reduced motion.
*   **Reason for rejection**: It is an anti-goal. The voices rotate only in the headline.

#### L-E: A static "Želim …" sentence instead of a rotating one

*   **Pros**: No motion, no timer, no pause control, and only one implementation to test in each of Dart and JavaScript.
*   **Cons**: Nothing draws attention to the ways. The chip row is the only entry point.
*   **Reason for rejection**: The curator chose the rotating headline as a taste decision. The pause, touch, focus and reduced-motion rules above limit its cost.

### Delivery

#### D1: Two separate designs: taxonomy first, content later

*   **Pros**: Smaller reviews. The structure could ship without waiting for 47 descriptions.
*   **Cons**: Every listing would need its own review in each design.
*   **Reason for rejection**: One design with two stages keeps the structure shippable on its own. It does not avoid double review: the curator reviews the full classification diff in stage 1, and again, together with the new description, in each stage 2 batch. This double review is accepted, because a wrong classification is cheaper to catch before the descriptions are rewritten on top of it.

#### D2: Automatic classification (the existing `suggest_assignments.py` with the Anthropic API)

*   **Pros**: Fast. The script already exists.
*   **Cons**: That pipeline produced the 25 unchecked categories this step replaces.
*   **Reason for rejection**: The brief rejected a permanent LLM extraction pipeline. Drafting happens in a Claude Code session, and the curator reviews it as a diff. The script and `seed_paths.py` are deleted, because both are built on categories and paths.

## Open Questions

*   **ZG LegalBot.** Its site (sggz.augument.hr) is unreachable. Decide in the `pravo` batch whether it stays. If it goes, `data/events/zgbit-12.yaml` references it, so first change that item to an inline `{title, url, blurb}` entry (see item 6).
*   **The new budget and procurement listings.** Five drafted and link-checked candidates are in [reviews/step3_novac_candidates.md](reviews/step3_novac_candidates.md): EOJN RH, the state budget, the court registry, the City of Zagreb budget and the treasury payments search. Open: who goes in `by` for EOJN RH (Narodne novine operates the portal; the Ministry of Economy runs the procurement system), and whether the treasury payments listing (an extra candidate) is added.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Preconditions and order of work

1.  **Precondition (hard gate).** `feature/app-notes` (step 5) is approved and merged into `feature/static-site`. Nothing in this plan starts before that. Four Flutter files are edited by both steps (`lib/main.dart`, `lib/data/data_result.dart`, `lib/data/source_repository.dart`, `lib/widgets/source_detail.dart`), and the step 5 test `test/notes_test.dart` builds `Catalog(categories: …)` and a version-2 fixture, so it breaks too.
    *   **Step 5 baseline** (merged into `feature/static-site` on 2026-11-26 as commit 08cd02b and checked against the code). `Catalog` has `series`, `notes`, `notesFor` and `copyWith(isRefreshing)`. `ActivismSource` has `seenAt`. `_parse` reads the optional top-level `series` and `events`. `lib/providers/notes_provider.dart` has `currentCatalogProvider`. `lib/widgets/notes.dart` has `NotesTeaser` and `SeenAtSection` (the "Viđeno na" block, used by `source_detail.dart`). `openSourceDetail` is in `source_detail.dart`. `SourceGrid` takes a `header` that scrolls with the cards. `scripts/capture_screenshots.sh` never re-captures an existing screenshot and writes repo-relative paths to `data/url_mapping.txt`.
    *   Items 32, 33, 43, 44 and 48 describe the step 3 change only, to be applied on top of that baseline.
2.  **Stage 1** has two commits on `feature/static-site`, made in this order. Every commit leaves `flutter test`, `pytest` and the app working.
    *   **S1.1, structure (data, build, listing pages and app):**
        *   the vocabulary files and the migrated `data/sources.yaml`;
        *   the Python changes and tests;
        *   the regenerated `assets/catalog.json` and `site/` (the bundled catalog is v3, and the app that reads it is in the same commit);
        *   all Flutter changes and Flutter tests.

        After S1.1 the listing pages show the new taxonomy as plain text. The home page is unchanged: it keeps the Pagefind UI and has no filters. The Flutter app has the new filters.
    *   **S1.2, website filters:** `filter.js`, the home page template, card attributes, the CSS, links on the listing pages, the site tests and the documentation updates.
3.  **Curator gate inside S1.1.** Before S1.1 is committed, the curator reviews the full first classification (Appendix B, as it appears in the `data/sources.yaml` diff) and the eight domain entries, and the stage 1 warning counts. The commit waits for the curator's approval. This is the only stop in stage 1. It is the first of two reviews of each classification; the second is in stage 2.
4.  **Stage 2** is eight data-only commits, one per batch (see [Stage 2 batches](#stage-2-batches)). Each one stops for the curator's review.

### Target Files to Create/Modify

#### Data

##### 1. `data/domains.yaml` (Create)

*   **Type / Scope**: Vocabulary data (S1.1).
*   **Proposed Changes**: A top-level key `domains` holds a list of 8 entries in the order of Appendix A: `vlast`, `novac`, `pravo`, `prostor`, `okolis`, `promet`, `drustvo`, `digitalno`. Each entry has `id`, `name`, a one-sentence Croatian `description` and `dcat`. The names, descriptions and codes are in Appendix A.

##### 2. `data/ways.yaml` (Create)

*   **Type / Scope**: Vocabulary data (S1.1).
*   **Proposed Changes**: A top-level key `ways` holds 6 entries in the order `inform`, `watch`, `request`, `join`, `learn`, `build`. Each has `id`, `chip`, `imperative`, `first_person` and `headline`, with the values in Appendix A. The `build` chip is "Gradnja" (see Appendix A).

##### 3. `data/kinds.yaml` (Create)

*   **Type / Scope**: Vocabulary data (S1.1).
*   **Proposed Changes**: A top-level key `kinds` holds `{id, name}` entries in this order:
    *   `data` (Podaci);
    *   `tool` (Alat);
    *   `organisation` (Organizacija);
    *   `community` (Inicijativa);
    *   `reading` (Za čitanje).

##### 4. `data/regions.yaml` (Create)

*   **Type / Scope**: Vocabulary data (S1.1).
*   **Proposed Changes**: A top-level key `regions` holds `{id, name}` entries in this order:
    *   `zagreb` (Zagreb);
    *   `croatia` (Hrvatska);
    *   `eu` (EU).

##### 5. `data/categories.json` (Delete)

*   **Type / Scope**: Vocabulary data (S1.1).
*   **Proposed Changes**: Removed. The four files above replace it.

##### 6. `data/sources.yaml` (Modify)

*   **Type / Scope**: Curated listings (S1.1).
*   **Proposed Changes**: The migration is done by Claude in one session, as text edits to the file, not by code. No tool re-serialises the YAML, so quoting, wrapping and indentation stay as they are. The file has no comments today (`grep -c '^\s*#' data/sources.yaml` prints 0). Inputs for each listing: its title, description, old `type`, `categories` and `paths`, and the vocabulary definitions in Appendix A. The result is [Appendix B](#appendix-b-first-classification-claudes-draft), which Claude drafted from these inputs and which the curator reviews at the gate. Steps, in this order:
    1.  **Event conversions** (the `type: event` listings have no valid `kind`, so they are handled first):
        *   `bajsanje-jarun` is deleted.
        *   `gong-skolica-sibenik` is deleted. `gong` gets the `learn` way, and its description is not changed in stage 1.
        *   `dei-2026` is replaced by a new listing:
            *   `id: srce`
            *   `title: SRCE`
            *   `url: https://www.srce.unizg.hr/`
            *   `by`: as on `srce-alati`
            *   `kind: organisation`
            *   `region: croatia`
            *   a timeless one-sentence description of the centre

        **Check that no note references the removed IDs:** `grep -rnE "bajsanje-jarun|gong-skolica-sibenik|dei-2026" data/events` prints nothing. Today `data/events/zgbit-12.yaml` uses only `zg-legalbot`, `mrezapoint` and `zagreen`. **Rule for any later removal** (for example ZG LegalBot): run the same grep for the ID first. If a note references it, change that note item to an inline `{title, url, blurb}` entry before deleting the listing. No redirect is needed for `/izvori/<id>/`, because those pages exist only on this unpushed branch.
    2.  **Fields on every listing:** remove `categories`, `paths` and `type`. Add `domains` (1–2), `ways` (1–2), `kind` and `region`.
        *   Kind: `dataset` becomes `data`, `tool` stays `tool`, `information` becomes `reading`, and `organization` becomes `organisation`, or `community` for informal groups.
        *   Domains, ways and the four region corrections are in Appendix B.
        *   The key order within a listing is `id`, `title`, `url`, `by`, `organizer`, `description`, `kind`, `region`, `domains`, `ways`, `socials`, `checked`. It is applied to every entry, so existing keys move. `socials` moves after `ways` (today it sits between `categories` and `paths`).
    3.  **No `checked` dates** in stage 1.

    The result has 45 listings: 47, minus 3 removed, plus `srce`. **Check:** a one-off Python snippet (not committed) loads `git show HEAD:data/sources.yaml` and the new file and asserts that, for every surviving ID, `title`, `url`, `by`, `organizer`, `socials` and `description` are unchanged, except `srce`.

##### 7. `data/og_metadata.json` (Modify) and `assets/screenshots/b17a6e64953e334d0afe4d650695af4c.jpg`, `978588198d74797faa98acc89e1d8947.jpg`, `c844b6d41d0ff361c8a23459cf80267a.jpg` (Delete)

*   **Type / Scope**: Cache and generated screenshots of the three removed event listings (GONG školica, DEI 2026, Bajsanje) (S1.1).
*   **Proposed Changes**: `fetch_og_data.sh` never prunes and the capture script only adds, so these are removed by hand, **before** `update.sh` runs:
    *   `jq 'del(.["https://bajsanje.informacija.hr/"], .["http://dei.srce.hr/"], .["https://gong.hr/2026/02/24/prijavi-se-na-prvu-gongovu-skolu-za-lokalne-aktiviste-u-sibeniku/"])' data/og_metadata.json > data/og.tmp && mv data/og.tmp data/og_metadata.json` (jq keeps the file's current formatting);
    *   the three JPEGs above are deleted.

    Check: `jq 'keys|length' data/og_metadata.json` prints 44 before `update.sh`. After it, the count is 45 (the SRCE URL is added).

##### 8. `data/url_mapping.txt`, `assets/screenshots/<md5>.jpg` for `srce` (Modify / Create, generated)

*   **Type / Scope**: Generated by `scripts/update.sh` (S1.1).
*   **Proposed Changes**: The OG fetch and the screenshot capture add the new SRCE URL. After the step 5 merge the capture script skips screenshots that already exist, so a run only captures new URLs. This also holds for every stage 2 run, which therefore does not churn `assets/screenshots/`.

##### 9. `assets/catalog.json` and `site/` (Modify, generated)

*   **Type / Scope**: Build output (S1.1, S1.2, and every stage 2 commit).
*   **Proposed Changes**: Regenerated by `scripts/build.py` in every commit that changes data or the build. Never edited by hand.

#### Python build (`scripts/`)

##### 10. `scripts/catalog/model.py` (Modify)

*   **Type / Scope**: Python dataclasses (S1.1).
*   **Proposed Changes**:
    *   **`Category` is deleted.** Three dataclasses are added: `Domain(id, name, description, dcat)`, `Way(id, chip, imperative, first_person, headline)` and `Term(id, name)`, used for kinds and regions.
    *   **`Listing`:**
        *   loses `categories`, `paths` and `type`;
        *   gains `domains`, `ways`, `kind` and `checked: str = ""`. `domains` and `ways` hold the raw YAML value, so validation can reject a scalar;
        *   gains `legacy_fields: list`, the names of any removed keys found in the YAML entry;
        *   `kind` has the default `""`, and an empty `kind` is a validation error. `region` stays a string.
    *   **`Catalog`:** `categories` is replaced by `domains`, `ways`, `kinds` and `regions`.

##### 11. `scripts/catalog/load.py` (Modify)

*   **Type / Scope**: Python loader (S1.1).
*   **Proposed Changes**:
    *   **Vocabulary files:** it reads the four files, each through its top-level key, and keeps file order. A missing file is a load error that names the file. It no longer reads `categories.json`.
    *   **New listing fields:** `domains`, `ways`, `kind` and `checked`. `checked` goes through the existing `_s()`, so a YAML date becomes an ISO string.
    *   **Removed keys:** if `categories`, `paths` or `type` is present on an entry, its name is put in `legacy_fields`.
    *   **`Catalog` construction:** the call at the end of `load()` (line 82) uses keyword arguments, because its positional order changes.

##### 12. `scripts/catalog/validate.py` (Modify)

*   **Type / Scope**: Python validation (S1.1).
*   **Proposed Changes**:
    *   `PATH_IDS` and the category and path checks are deleted.
    *   **`validate(catalog) -> list[Error]`** keeps its signature and applies the error rules of Technical Plan › Validation, with the existing `Error(file, ref, field, message)`. Vocabulary ID checks reuse `_check_ids` with the file name. Each legacy field gives one error, "removed field; see data/domains.yaml, ways.yaml, kinds.yaml".
    *   **New `find_warnings(catalog) -> list[Error]`:** for each domain and way used by fewer than 3 listings, one warning. Its `file` is the vocabulary file, its `ref` the value ID, its `field` "count", and its message "used by N listing(s); minimum 3".

##### 13. `scripts/catalog/export.py` (Modify)

*   **Type / Scope**: Python export (S1.1).
*   **Proposed Changes**:
    *   `SCHEMA_VERSION = 3`.
    *   **`to_dict` key order:** `schemaVersion`, `generatedAt`, `domains`, `ways`, `kinds`, `regions`, `listings`, `series`, `events`. Domains export `{id, name, description, dcat}`. Ways export `{id, chip, imperative, firstPerson, headline}`. Kinds and regions export `{id, name}`.
    *   **`_listing`** writes, in this order: `id`, `url`, `title`, `description`, `image`, `image_og`, `site_name`, `domains`, `ways`, `kind`, `region`, always; then `checked`, `by`, `organizer` and `socials`, only when set; then `seenAt`.

##### 14. `scripts/catalog/site.py` (Modify)

*   **Type / Scope**: Python site renderer (S1.1, plus the home page globals used in S1.2).
*   **Proposed Changes**:
    *   **Jinja globals:** the vocabulary lists in file order (`domains`, `ways`, `kinds`, `regions`) and lookup dicts `domain_by_id`, `way_by_id`, `kind_by_id` and `region_by_id`.
    *   **No new page context.** `listing.checked` is formatted with the existing `hr_date` filter.
    *   `site.py` already copies `scripts/static/` to `site/static/`, so `filter.js` is served at `/static/filter.js`.

##### 15. `scripts/build.py` (Modify)

*   **Type / Scope**: Python entry point (S1.1).
*   **Proposed Changes**: After validation passes, call `find_warnings` and print the warnings as described in Technical Plan › Validation. Warnings do not change the exit code. `--check` is unchanged.

##### 16. `scripts/templates/index.html` (Modify)

*   **Type / Scope**: Jinja template (S1.2). In S1.1 the file is unchanged.
*   **Proposed Changes**:
    *   **Removed:** the `head` block with the Pagefind UI stylesheet and script, the `<div id="search">` and the `PagefindUI` initialiser.
    *   **Added**, in the order given under Website › Home page structure:
        *   `<div id="filters" hidden data-pagefind-ignore>`, containing:
            *   **The headline:** `<p class="want">Želim <button type="button" id="want" data-voices='…'>{{ ways[0].headline }}</button> <button type="button" id="want-pause">Zaustavi promjenu teksta</button></p>`. `data-voices` is a JSON array `[{"id","headline","firstPerson"}]` built from `ways` in file order with `tojson`.
            *   **Search:** `<input type="search" id="q" aria-label="Pretraži katalog">`, a `<p id="search-status" role="status">`, and an empty `<ul id="note-hits">` under the heading "Također u bilješkama", hidden while empty.
            *   **Way chips:** a `<fieldset class="ways">` with a visually hidden legend "Želim" and 7 radio inputs named `zelim` (ids `zelim-<id>`): value `""` labelled "Sve", then each way, labelled with its `chip`.
            *   **The toggle:** `<button type="button" id="filter-toggle" aria-expanded="false" aria-controls="filter-panel">Filteri <span id="filter-count"></span></button>`.
        *   `<div id="catalog-layout">` with:
            *   `<aside id="filter-panel" hidden data-pagefind-ignore>` with three fieldsets of checkboxes, from the vocabularies: Tema (`name="tema"`, from `domains`), Vrsta (`name="vrsta"`, from `kinds`) and Mjesto (`name="mjesto"`, from `regions`);
            *   `<div id="catalog-main">` with `<p id="result-count" role="status"></p>`, `<p id="no-results" role="status" hidden>Nema rezultata. <button type="button" id="clear">Očisti filtre</button></p>`, the existing "Iz bilježaka" section and the existing catalog section with its card grid.
        *   The page loads `<script type="module" src="/static/filter.js"></script>`.

##### 17. `scripts/templates/_listing_card.html` (Modify)

*   **Type / Scope**: Jinja partial (S1.2).
*   **Proposed Changes**: `<article class="card">` gains `data-id`, `data-ways` (`l.ways|join(' ')`), `data-domains` (`l.domains|join(' ')`), `data-kind` and `data-region`. The card shows its kind name in the existing `<small>` line, before the organiser.

##### 18. `scripts/templates/listing.html` (Modify)

*   **Type / Scope**: Jinja template (S1.1 for the content, S1.2 for the links).
*   **Proposed Changes**: After the description, a definition list:
    *   **Tema:** each domain name. In S1.1 it is plain text; in S1.2 each becomes a link to `/?tema=<id>`.
    *   **Želim:** each way, labelled with its `imperative`. Plain text in S1.1; in S1.2 a link to `/?zelim=<id>`.
    *   **Vrsta:** the kind name.
    *   **Mjesto:** the region name.

    When `listing.checked` is set, it is followed by `<p><small>Provjereno: {{ listing.checked | hr_date }}</small></p>`. This part is S1.1.

##### 19. `scripts/static/filter.js` (Create)

*   **Type / Scope**: Browser ES module, no dependencies, under 250 lines including the headline and search handling (S1.2).
*   **Proposed Changes**: It implements Technical Plan › Website. In short:
    *   **State:** read from `location.search` (unknown IDs dropped), written with `history.replaceState` in the fixed key order `zelim`, `tema`, `vrsta`, `mjesto`, `q`, leaving out empty keys.
    *   **Apply:** sets `card.hidden`, updates `#result-count`, `#no-results` and `#filter-count`.
    *   **Search:** the debounced Pagefind lookup with the stale-response counter, the URL-to-ID mapping, the note-hit list and the failure message.
    *   **Headline:** the rotation, pause, selection and reduced-motion rules. It also listens for changes of the reduced-motion media query.
    *   **Toggle:** `#filter-toggle` flips `aria-expanded` and the panel's `hidden`. The script never sets `aria-hidden` on hidden elements (Pico's `[aria-hidden=false][hidden]` rule would show them).
    *   **Startup:** remove `hidden` from `#filters`, add the class `js` to `#catalog-layout`, read the state, set the controls, call `apply`, then run the search if `q` is set.

##### 20. `scripts/static/site.css` (Modify)

*   **Type / Scope**: Stylesheet (S1.2).
*   **Proposed Changes**:
    *   **The headline:** `.want { font-size: clamp(1.5rem, 4vw, 2.25rem); }`. The `#want` button has `background: none; border: 0; padding: 0; width: auto; font: inherit; color: var(--pico-primary); text-decoration: underline;`. `#want-pause` is a small text button (`font-size: .85rem`).
    *   **Way chips:** the radio inputs are visually hidden, and each label is a pill (`border-radius: 999px`, `padding: .25rem .9rem`). The checked one has `background: var(--pico-primary-background)` and white text. A visible focus ring appears on `:focus-visible`.
    *   **Phone (below 1024 px):** `.ways` is a flex row with `overflow-x: auto; white-space: nowrap`, and the panel sits below the toggle.
    *   **From 1024 px up:** `#catalog-layout` is `display: grid; grid-template-columns: 220px 1fr; gap: 2rem`. `#filter-panel` is `position: sticky; top: 1rem; max-height: calc(100vh - 2rem); overflow-y: auto`. `#filter-toggle` is `display: none`, and the panel is always shown through `.js #filter-panel[hidden] { display: block !important; }`.
    *   **Hidden content:** Pico sets `[hidden] { display: none !important; }`, so any other rule that shows a hidden element needs `!important` and a more specific selector, as in the previous rule. Cards use the `hidden` attribute and need no extra rule.

##### 21. `scripts/suggest/suggest_assignments.py`, `scripts/suggest/seed_paths.py` (Delete)

*   **Type / Scope**: Python scripts (S1.1).
*   **Proposed Changes**: Deleted (Alternative D2). `generate_feature_graphic.py` stays.

##### 22. `scripts/update.sh` (Modify)

*   **Type / Scope**: Shell (S1.1).
*   **Proposed Changes**: The header comment that points to `suggest_assignments.py` (line 17) is removed.

##### 23. `scripts/requirements.txt` (Modify)

*   **Type / Scope**: Python dependency pins (S1.1).
*   **Proposed Changes**: The `anthropic` pin is removed. `suggest_assignments.py` was its only user: `grep -rn anthropic scripts --include=*.py --exclude-dir=node_modules --exclude-dir=.venv` finds nothing afterwards. The file is a fingerprint input, so the next build writes a new fingerprint. Existing venvs keep the package until they are recreated.

#### Python tests (`scripts/tests/`)

##### 24. `scripts/tests/fixtures/data/{domains,ways,kinds,regions}.yaml` (Create) and `scripts/tests/fixtures/data/categories.json` (Delete)

*   **Type / Scope**: Test fixtures (S1.1).
*   **Proposed Changes**: Small vocabularies: 2 domains (`novac` and `promet`), 2 ways (`watch` and `build`), 2 kinds (`data` and `tool`), 2 regions (`zagreb` and `croatia`).

##### 25. `scripts/tests/fixtures/data/sources.yaml` (Modify)

*   **Type / Scope**: Test fixture (S1.1).
*   **Proposed Changes**: The fixture listings drop `categories`, `paths` and `type`, and get valid `domains`, `ways`, `kind` and `region` values. One listing gets `checked: 2026-11-20`.

##### 26. `scripts/tests/test_validate.py` (Modify)

*   **Type / Scope**: Unit tests (S1.1).
*   **Proposed Changes**:
    *   **Removed:** `test_unknown_category` and `test_unknown_path`.
    *   **Added, one error each:** an unknown domain, way, kind and region; 3 domains; 3 ways; no domain; no way; a duplicate ID in a list; a scalar `domains`; a missing `kind` and `region`; a bad `checked` date; a legacy field; a duplicate vocabulary ID; an empty vocabulary file; a way with an empty voice.
    *   **Added, warnings:** a domain or way below 3 listings appears in `find_warnings` and not in `validate`; a kind or region below 3 gives no warning.

##### 27. `scripts/tests/test_export.py` (Modify)

*   **Type / Scope**: Unit tests (S1.1).
*   **Proposed Changes**:
    *   **Top-level keys:** the assertion on line 13 is updated to the v3 order, `schemaVersion == 3` is asserted, and the `d["categories"][0]` assertion (line 14) is removed.
    *   **Vocabulary shapes:** assert the way object `{id, chip, imperative, firstPerson, headline}` and the domain object with `description` and `dcat`.
    *   **Listing keys:** a listing has `domains`, `ways`, `kind` and `region`, and has no `categories`, `paths` or `type`. `checked` appears only on the fixture listing that has it.

##### 28. `scripts/tests/test_load.py` (Modify)

*   **Type / Scope**: Unit tests (S1.1).
*   **Proposed Changes**: Add tests that the vocabularies keep file order, that a YAML `checked` date becomes an ISO string, and that a missing vocabulary file is reported by name.

##### 29. `scripts/tests/test_site.py` (Modify)

*   **Type / Scope**: Unit tests. S1.1 and S1.2 each own the tests of their own templates.
*   **Proposed Changes**:
    *   **S1.1:** the listing page shows domains, ways, kind and region as text, and the Croatian "Provjereno" date (and no date on an unchecked listing). `test_home_has_notes_block` is unchanged, because `index.html` is unchanged.
    *   **S1.2:**
        *   `test_expected_files` also expects `static/filter.js`;
        *   `test_home_has_notes_block` asserts `id="q"` instead of `id="search"`;
        *   cards carry the exact `data-ways`, `data-domains`, `data-kind` and `data-region` values for one fixture card;
        *   `<div id="filters" hidden` and `<aside id="filter-panel" hidden` are present;
        *   the panel lists the vocabularies in file order;
        *   `data-voices` on `#want` lists the ways in file order;
        *   the home page has no Pagefind UI and loads `/static/filter.js`;
        *   listing pages link domains and ways (`href="/?tema=novac"`, `href="/?zelim=watch"`).

#### Flutter app (`lib/`, S1.1)

##### 30. `lib/data/vocabulary.dart` (Create)

*   **Type / Scope**: Dart model, plain classes with `fromJson`, no code generation, like the current `ActivismCategory` (S1.1).
*   **Proposed Changes**:
    *   **Classes:** `Domain {id, name, description, dcat}`, `Way {id, chip, imperative, firstPerson, headline}` and `VocabTerm {id, name}`.
    *   **`Vocabulary {domains, ways, kinds, regions}`:** `Vocabulary.fromJson(Map catalogJson)` reads the four top-level arrays. Lookups: `Domain? domain(id)`, `Way? way(id)`, `String kindName(id)` and `String regionName(id)`. The last two return the ID when it is unknown.

##### 31. `lib/data/activism_source.dart` (Modify) and its generated `activism_source.freezed.dart` / `activism_source.g.dart`

*   **Type / Scope**: Freezed model (S1.1).
*   **Proposed Changes**:
    *   **Removed:** `categories`, with its two JSON converter functions and the categories import, plus `paths` and `type`.
    *   **Added:** `@Default([]) List<String> domains`, `@Default([]) List<String> ways`, `@Default('') String kind` and `@Default('') String region`. `region` replaces the nullable `String? region`. A search of `lib/` and `test/` for `region` shows no other use of it today. After the change, `dart run build_runner build --delete-conflicting-outputs` regenerates the two generated files, and `flutter analyze` must pass.

##### 32. `lib/data/data_result.dart` (Modify, on top of step 5)

*   **Type / Scope**: Dart model, `Catalog` (S1.1).
*   **Proposed Changes**: `List<ActivismCategory> categories` is replaced by `Vocabulary vocabulary`. `copyWith` passes it through. The step 5 fields (`series`, `notes`) stay unchanged.

##### 33. `lib/data/source_repository.dart` (Modify, on top of step 5)

*   **Type / Scope**: Dart repository (S1.1).
*   **Proposed Changes**:
    *   `kSupportedSchemaVersion = 3`. The doc comment says "the `schemaVersion` this app reads".
    *   **`_parse`** throws `UnsupportedSchemaException` when `version != kSupportedSchemaVersion`, where today it only checks `>`. The exception message and the docstrings that say "highest" and "newer" (lines 10, 13 and 59) say "the version this app reads". `_parse` builds `Vocabulary.fromJson(json)`, and the `ActivismCategories.setCategories` call and its comment are deleted. The step 5 handling of `series` and `events` stays.
    *   **Cache keys:** `_catalogKey = 'catalog.v3'`, and `'catalog.v2'` is added to `_legacyKeys`.

##### 34. `lib/data/activism_path.dart`, `lib/data/activitsm_categories.dart` (Delete)

*   **Type / Scope**: Dart (S1.1).
*   **Proposed Changes**: Deleted. No taxonomy remains in Dart.

##### 35. `lib/providers/sources_provider.dart` (Modify)

*   **Type / Scope**: Riverpod providers (S1.1).
*   **Proposed Changes**: Both `ActivismCategories.setCategories` calls and the import are removed. Added: `final vocabularyProvider = Provider<Vocabulary?>((ref) => ref.watch(catalogProvider).value?.vocabulary);`.

##### 36. `lib/providers/filter_provider.dart` (Modify)

*   **Type / Scope**: Riverpod state (S1.1).
*   **Proposed Changes**:
    *   **`FilterState`:** `String? way`, `Set<String> domains`, `Set<String> kinds`, `Set<String> regions` and `String searchQuery`, and a getter `int get panelCount => domains.length + kinds.length + regions.length`. A nullable `way` cannot be cleared through `copyWith`, so `FilterState` has no `copyWith` for it: each notifier method builds a new `FilterState`, as `selectPath` does today.
    *   **`FilterNotifier` methods:** `selectWay(String? id)` (null means "Sve", and the panel and query are kept), `toggleDomain`, `toggleKind`, `toggleRegion`, `clearPanel()` (the three groups only), `clearAll()` (the way, the three groups and the query) and `setSearchQuery(String q)` (name kept).
    *   **Top-level pure function** `List<ActivismSource> applyFilter(List<ActivismSource> all, FilterState f)` with the rules in Technical Plan › App. `filteredSourcesProvider` calls it.

##### 37. `lib/widgets/want_headline.dart` (Create)

*   **Type / Scope**: Flutter widget (S1.1).
*   **Proposed Changes**: `WantHeadline` (a `ConsumerStatefulWidget`) implements the headline rules of Technical Plan › Website:
    *   **Source:** it reads `vocabularyProvider`. When the vocabulary is null or has no ways, it renders `SizedBox.shrink()`.
    *   **Text and rotation:** "Želim " plus a tappable underlined headline voice. A `Timer.periodic(3 s)` advances the index. It does not advance while a way is selected, the pointer is over it (`MouseRegion`), it has focus (`Focus`), a press is in progress (`Listener` pointer down/up/cancel), or the pause button has been used.
    *   **Transition:** an `AnimatedSwitcher` fades for 300 ms.
    *   **Tap:** calls `selectWay` with the way shown when the press began. When `selectWay(null)` ("Sve") arrives, the index resets to 0.
    *   **Pause button:** a small `TextButton` ("Zaustavi promjenu teksta" / "Nastavi promjenu teksta"), hidden under reduced motion. Its state is kept in the widget state only.
    *   **Reduced motion:** when `MediaQuery.disableAnimationsOf(context)` is true, there is no timer, and the text is the `firstPerson` voice, without the prefix, of the selected way or of the first way in the vocabulary.
    *   **Semantics:** a button labelled with the shown sentence, with `liveRegion: false`.
    *   **Lifetime:** the timer is cancelled in `dispose`.

##### 38. `lib/widgets/way_chip_row.dart` (Create)

*   **Type / Scope**: Flutter widget (S1.1).
*   **Proposed Changes**: `WayChipRow({bool wrap = false})` shows "Sve" plus one `PillChip` (`common.dart`) per way, using its `chip` label. It reads the selection from `filterProvider` and calls `selectWay`. With `wrap: false` (phone) it is a horizontal `SingleChildScrollView`; with `wrap: true` (desktop) it is a `Wrap`.

##### 39. `lib/widgets/filter_panel.dart` (Create)

*   **Type / Scope**: Flutter widget (S1.1).
*   **Proposed Changes**:
    *   **`FilterPanel`:** a `ConsumerWidget` with three labelled groups (TEMA, VRSTA, MJESTO). Each value is a dense `CheckboxListTile` bound to the toggle methods, in vocabulary order. An "Očisti" text button calls `clearPanel`.
    *   **`showFilterSheet(BuildContext)`:** opens `FilterPanel` in a scrollable `showModalBottomSheet`. Its bottom button "Prikaži (N)" shows the current result count and closes the sheet. Changes apply at once.

##### 40. `lib/widgets/mobile_layout.dart` (Modify)

*   **Type / Scope**: Flutter widgets (S1.1).
*   **Proposed Changes**: `MobilePathRow` and `MobileFilterRow` are deleted. `MobileFilterButton` (a `ConsumerWidget`) is an outlined button "Filteri" plus " (N)" when `panelCount > 0`; it calls `showFilterSheet`. `MobileHeader` and `MobileSearchBar` are unchanged.

##### 41. `lib/widgets/desktop_layout.dart` (Modify)

*   **Type / Scope**: Flutter widgets (S1.1).
*   **Proposed Changes**: `DesktopSidebar` loses `filters`, `onToggle`, `selectedPath` and `onSelectPath`. The paths list and the KATEGORIJE block are replaced by `FilterPanel`. `PathNavItem` is deleted. The disclaimer, the suggest button and the freshness banner stay. `DesktopHeader` (search field plus count) is unchanged, and `WantHeadline` is placed above it in `main.dart`.

##### 42. `lib/widgets/source_card.dart` (Modify)

*   **Type / Scope**: Flutter widgets (S1.1).
*   **Proposed Changes**:
    *   `SourceListCard` and `SourceGridCard` replace their category chips with domain chips. A domain chip is selected when its ID is in `filterProvider.domains`. The kind name is added as small text. Names come from `vocabularyProvider`.
    *   `SourceGrid` gets an empty state: "Nema rezultata" with an "Očisti filtre" button, which `main.dart` wires to `clearAll` plus clearing the search field.

##### 43. `lib/widgets/source_detail.dart` (Modify, on top of step 5)

*   **Type / Scope**: Flutter widget (S1.1).
*   **Proposed Changes**: The category chip block (`CategoryChip`) is removed. Added: domain chips, one line per way using its `imperative` voice, and kind and region as text. The step 5 "Viđeno na" block is unchanged.

##### 44. `lib/main.dart` (Modify, on top of step 5)

*   **Type / Scope**: Flutter home screen (S1.1).
*   **Proposed Changes**: Both layouts follow the widget trees in Technical Plan › App. `_buildMobile` and `_buildDesktop` no longer pass the category and path arguments. The callers of `searchQuery` and `setSearchQuery` (lines 132 and 158) are unchanged, because the names are kept. The step 5 `NotesTeaser` and `DisclaimerNote` header stays on the mobile list.

#### Flutter tests (`test/`, S1.1)

##### 45. `test/source_repository_test.dart` (Modify)

*   **Type / Scope**: Unit tests (S1.1).
*   **Proposed Changes**:
    *   **Fixture:** `catalogJson()` emits v3: the four vocabularies, and a listing with `domains`, `ways`, `kind` and `region`.
    *   **Cache key:** the tests 'a corrupt cache falls back to the bundled catalog' (line 131) and 'a higher schemaVersion in the cache falls back to the bundled catalog' (line 152) write `catalog.v3` instead of `catalog.v2`. Without this they would pass without testing anything. The last assertion of 'old cache keys are removed after the first save' (line 172) expects `catalog.v3` not null, and the legacy list also gets `catalog.v2`.
    *   **Vocabulary asserts:** lines 68 and 82 assert `local.vocabulary.domains` instead of `local.categories`.
    *   **Replaced:** 'listings get their categories on the first parse' (line 97) becomes 'the vocabulary and listing IDs parse together'.
    *   **Kept:** the two 'higher schemaVersion' tests keep `kSupportedSchemaVersion + 1`.
    *   **Added:** 'a lower schemaVersion in the cache falls back to the bundled catalog' and 'a lower schemaVersion from the remote keeps the cached data', both with `kSupportedSchemaVersion - 1`.

##### 46. `test/filter_provider_test.dart` (Create)

*   **Type / Scope**: Unit tests of `applyFilter` and the notifier (S1.1).
*   **Proposed Changes**: Cases: no filter returns everything; way only; two domains combine with OR; a domain plus a region combine with AND; a way plus a kind plus a query; a ticked domain that no listing carries returns an empty list; `selectWay(null)` clears the way and keeps the panel and query; selecting a way keeps the panel filters; `clearPanel` keeps the way and query; `clearAll` clears everything; `panelCount`.

##### 47. `test/want_headline_test.dart` (Create)

*   **Type / Scope**: Widget tests (S1.1).
*   **Proposed Changes**: Setup: `ProviderScope` with `vocabularyProvider.overrideWithValue(...)` set to a fixed vocabulary of 3 ways, inside `MaterialApp > Scaffold`. A step is `await tester.pump(const Duration(seconds: 3)); await tester.pump(const Duration(milliseconds: 300));` (the second pump finishes the fade). Each test ends by replacing the widget with `SizedBox`, so the timer is disposed. Cases:
    *   rotation: the text moves to the second way, then the third, then back to the first;
    *   press: `tester.startGesture` on the headline, pump 6 s, the text is unchanged; `gesture.cancel()` and one more step moves it on;
    *   hover: a mouse gesture (`createGesture(kind: PointerDeviceKind.mouse)`, `moveTo`) pauses it, and moving away resumes it;
    *   pause button: pressing it stops rotation for 6 s, pressing it again resumes;
    *   tap: selects the way shown at the press (check `filterProvider`), and the text no longer changes after 6 s; `selectWay(null)` through the container restarts it at the first way;
    *   reduced motion: `MediaQuery(data: const MediaQueryData(disableAnimations: true), …)` shows "Tražim informacije", has no pause button, and does not change after 6 s;
    *   null vocabulary (`overrideWithValue(null)`): nothing is rendered and nothing throws.

##### 48. `test/notes_test.dart` (Modify, on top of step 5)

*   **Type / Scope**: Step 5 tests (S1.1).
*   **Proposed Changes**: The v2 fixture (lines 38 and 47 on the step 5 branch) becomes v3 with the vocabularies and the new listing fields, and `Catalog(categories: [], …)` (line 196) becomes `Catalog(vocabulary: …)`. Line numbers are re-read after the merge.

#### Documentation

##### 49. `CLAUDE.md` (Modify)

*   **Type / Scope**: Project instructions (S1.2).
*   **Proposed Changes**:
    *   **Listing fields:** replace `type`, `categories` and `paths` with `kind`, `region`, `domains`, `ways` and `checked`.
    *   **Vocabulary files:** replace the `data/categories.json` line with the four vocabulary files.
    *   **Catalog:** change "`schemaVersion` 2; `categories`" to version 3 with the vocabulary arrays.
    *   **Data models:** replace `ActivismCategory` / `ActivismCategories` with `Vocabulary`.
    *   **Suggest scripts:** remove the line that mentions `suggest_assignments.py`.
    *   **Website section:** mention `static/filter.js`, that the URL query holds the filter state, and that Pagefind is no longer the only JavaScript.

##### 50. `docs/designs/data-contract-and-static-site.md` (Modify)

*   **Type / Scope**: Earlier design (S1.2).
*   **Proposed Changes**: In the Search bullet (line 247), "It is the only JavaScript on the site" gets a note that step 3 adds `static/filter.js` and uses the Pagefind JavaScript API instead of its default UI.

##### 51. `docs/designs/reviews/taxonomy_brainstorm_design.md` (already in place)

*   **Type / Scope**: Design history (S1.1).
*   **Proposed Changes**: The file already exists and is untracked. It is committed in S1.1 as it is. It is history: its status line and its two contradicting timing statements are not corrected, and the "Normative" role passes to Appendix A and the YAML files.

### Stage 2 batches

Each batch changes data only: `data/sources.yaml`, and on the curator's decision a vocabulary file. The generated files (`data/og_metadata.json`, `data/url_mapping.txt`, `assets/screenshots/`, `assets/catalog.json`, `site/`) are regenerated by `update.sh`. The workflow is in Technical Plan › Content workflow.

*   **Batch order** (the number of listings by primary domain in the first classification is in brackets): `novac` (4, plus the new budget and procurement listings), `vlast` (10), `pravo` (3), `prostor` (5), `okolis` (3), `promet` (4), `drustvo` (7), `digitalno` (9).
*   **Commit message:** "Content batch <domain>: descriptions and classification".
*   **After the last batch:**
    *   the build prints no warnings (the Verification Plan has the manual line);
    *   every listing has `checked`;
    *   a value that cannot reach 3 listings has been merged into the neighbour the curator chose, in the batch where that became clear.

### Verification Plan

*   **Build:**
    *   `scripts/.venv/bin/python scripts/build.py` exits 0. Stage 1 may print warnings; at the end of stage 2 the curator reads the output and confirms it has none (a manual line, not a test).
    *   Two builds in a row produce identical `site/` and `assets/catalog.json`, apart from `generatedAt`.
    *   `build.py --check` exits 0 after a build.
    *   `jq -r '.listings[].id' assets/catalog.json | wc -l` prints 45 after S1.1.
*   **Python tests:** `scripts/.venv/bin/pytest` passes after S1.1 and after S1.2.
*   **Flutter:**
    *   `dart run build_runner build --delete-conflicting-outputs`, then `flutter analyze` reports no issues;
    *   `flutter test` passes after S1.1;
    *   `grep -rE "ActivismCategor|ActivismPath|activitsm_categories|activism_path" lib test` finds nothing.
*   **Website, manual** (`build.py --serve`, headless browser at 375 px and 1280 px):
    *   **CUJ 1:** `/?tema=novac&vrsta=data` shows only matching cards. The controls reflect the URL after a reload, and an unknown ID in the URL is ignored.
    *   **CUJ 3:** way plus place plus a query narrows the grid, and note hits appear under the search box. A `--no-search` build shows the "Pretraga trenutno nije dostupna" message and the filters still work.
    *   **Headline:** it rotates every 3 s. It stops while hovered, while focused, and while the pointer is down (Chrome DevTools device mode, touch). The pause button stops and restarts it. Selecting a chip stops it, and "Sve" restarts it.
    *   **CUJ 4:** with `prefers-reduced-motion: reduce` emulated in DevTools (Rendering tab), the headline shows "Tražim informacije", has no pause button, and does not change for 10 s.
    *   **Accessibility:**
        *   keyboard only: Tab reaches the headline, the pause button, the search, the chips, the toggle and the checkboxes in order, with visible focus;
        *   the result count is announced as a status;
        *   375 px: no horizontal page scroll (`scrollWidth == 375`).
    *   **JavaScript disabled:** all cards show, and no filter controls are visible, also at 1280 px (the sidebar must not appear).
*   **App, manual** (Android emulator, phone and tablet width):
    *   CUJ 2 (tap the headline; touching it pauses the rotation);
    *   the "Filteri (N)" bottom sheet and "Prikaži (N)";
    *   the desktop-width sidebar;
    *   reduced motion with "Remove animations" turned on.

--------------------------------------------------------------------------------

## Appendix A: Vocabulary values

These are the values that S1.1 writes into the four YAML files. The domain descriptions are Claude's drafts, written here because no text existed; the curator edits them at the S1.1 gate. DCAT-AP codes are the EU theme codes.

### Domains (`data/domains.yaml`)

| id | name | description (draft) | dcat |
|---|---|---|---|
| `vlast` | Vlast i izbori | Rad vlasti, izbori, korupcija i imovina dužnosnika. | `[GOVE]` |
| `novac` | Novac i tvrtke | Proračuni, javna nabava, tvrtke i njihovo vlasništvo. | `[ECON]` |
| `pravo` | Propisi i pristup informacijama | Propisi, službena glasila i pravo na pristup informacijama. | `[JUST]` |
| `prostor` | Prostor i karte | Karte, prostorni podaci i planiranje prostora. | `[REGI]` |
| `okolis` | Okoliš i klima | Okoliš, klima, zelenilo i energija. | `[ENVI, ENER]` |
| `promet` | Promet i mobilnost | Javni prijevoz, biciklizam i prometni podaci. | `[TRAN]` |
| `drustvo` | Društvo i ljudska prava | Ljudska prava, zdravlje, obrazovanje i društvena pitanja. | `[SOCI, HEAL, EDUC]` |
| `digitalno` | Digitalno i otvoreni kod | Otvoreni kod, digitalna prava i alati za programere. | `[TECH]` |

"Grad" is not a domain. Zagreb is a place, covered by `region`.

### Ways (`data/ways.yaml`)

At most 2 per listing. Each way has a stable ID, one stable chip label and three voices. `inform` is given only when reading or looking something up is the listing's main use, so it does not become a catch-all like the old "information" category.

| id | chip | imperative | first_person | headline ("Želim …") |
|---|---|---|---|---|
| `inform` | Informacije | Saznaj | Tražim informacije | saznati |
| `watch` | Transparentnost | Prati odluke i novac | Pratim odluke i novac | pratiti odluke i novac |
| `request` | Zahtjevi i prijave | Zatraži i prijavi | Tražim odgovor | zatražiti odgovor |
| `join` | Zajednica | Uključi se | Pridružujem se | se uključiti |
| `learn` | Edukacija | Nauči | Učim | naučiti |
| `build` | Gradnja | Izgradi nešto | Radim projekt | nešto izgraditi |

**Decision: the `build` chip is "Gradnja".** The earlier chip "Podaci i alati" named a kind of thing and overlapped the kinds "Podaci" and "Alat", which weakens the idea of two independent axes. "Gradnja" was one of the two nouns considered in the brainstorm. It is a string in `ways.yaml` that the curator can change at the S1.1 gate.

### Kinds (`data/kinds.yaml`) and regions (`data/regions.yaml`)

| Kinds | Name | Regions | Name |
|---|---|---|---|
| `data` | Podaci | `zagreb` | Zagreb |
| `tool` | Alat | `croatia` | Hrvatska |
| `organisation` | Organizacija | `eu` | EU |
| `community` | Inicijativa | | |
| `reading` | Za čitanje | | |

**Decision: the `community` kind is labelled "Inicijativa".** "Zajednica" is already the chip of the way `join`, and two filters with the same label would confuse users. Mapping from the old `type`: dataset → `data`; tool → `tool`; organization → `organisation` or `community`; information → `reading`. `event` is not a kind (see item 6).

## Appendix B: First classification (Claude's draft)

**Claude's draft for the stage 1 curator review.** It covers the 45 listings after the event conversions (item 6). Sources: each listing's title and description, its old `type` and `paths`, the draft counts of the brainstorm design, and the vocabulary definitions in Appendix A. It has not been reviewed. The curator reviews it as the `data/sources.yaml` diff at the S1.1 gate, and again in each stage 2 batch. The first domain is the primary domain. Four regions are changed because the listing is about Zagreb (`kartografija-otpora`, `zg-legalbot`, `mrezapoint`, `zagreen`). `gong` carries `learn` because `gong-skolica-sibenik` is folded into it. The old category lists are not carried over: they were not reviewed.

| id | kind | region | domains (first = primary) | ways | from (old type; paths) |
|---|---|---|---|---|---|
| `gong` | `organisation` | `croatia` | `vlast` | `watch`, `learn` | organization; vlast,prava |
| `imamo-pravo-znati` | `tool` | `croatia` | `pravo`, `vlast` | `request` | tool; vlast,digitalno,prava |
| `mozaik-veza` | `tool` | `croatia` | `vlast`, `novac` | `watch` | tool; vlast |
| `detektor-imovine` | `tool` | `croatia` | `vlast`, `novac` | `watch` | tool; vlast |
| `sukob-interesa` | `tool` | `croatia` | `vlast` | `watch` | tool; vlast |
| `kartografija-otpora` | `tool` | `zagreb` | `drustvo` | `learn` | tool; grad,prava; region was `croatia` |
| `mreza-antifasistkinja-zagreb` | `organisation` | `zagreb` | `drustvo` | `join` | organization; prava |
| `parlametar` | `tool` | `croatia` | `vlast` | `watch` | tool; vlast |
| `portal-otvorenih-podataka` | `data` | `croatia` | `vlast`, `digitalno` | `build`, `inform` | dataset; none |
| `predizborna-obecanja` | `tool` | `croatia` | `vlast` | `watch` | tool; vlast |
| `predizborna-obecanja-podaci` | `data` | `croatia` | `vlast` | `build`, `watch` | dataset; vlast |
| `izborni-simulator` | `tool` | `croatia` | `vlast` | `learn` | tool; vlast |
| `portal-ostro` | `organisation` | `croatia` | `vlast` | `watch` | organization; vlast |
| `public-money-public-code` | `organisation` | `croatia` | `digitalno` | `join` | organization; digitalno |
| `code-for-croatia` | `community` | `croatia` | `digitalno` | `join`, `build` | organization; digitalno |
| `slobodna-domena` | `organisation` | `croatia` | `digitalno` | `build`, `join` | organization; digitalno |
| `popravi-to` | `tool` | `croatia` | `prostor` | `request` | tool; grad |
| `srce-opencode` | `tool` | `croatia` | `digitalno` | `build` | tool; digitalno |
| `srce-alati` | `tool` | `croatia` | `digitalno` | `build` | tool; none |
| `srce` | `organisation` | `croatia` | `digitalno` | `learn` | new (replaces `dei-2026`) |
| `hoodica-myth-code` | `tool` | `croatia` | `novac`, `pravo` | `inform` | tool; digitalno |
| `zagreb-smart-city` | `tool` | `zagreb` | `digitalno`, `vlast` | `inform`, `build` | tool; grad |
| `grad-zagreb-geoportal` | `data` | `zagreb` | `prostor` | `inform` | dataset; grad |
| `geohub-zagreb` | `data` | `zagreb` | `prostor` | `build` | dataset; grad |
| `zagreb-3d-model` | `tool` | `zagreb` | `prostor` | `inform` | tool; grad |
| `bajs-statistika` | `tool` | `zagreb` | `promet` | `inform`, `build` | tool; okolis,grad |
| `zelena-akcija` | `organisation` | `croatia` | `okolis` | `join`, `request` | organization; okolis,prava |
| `pametni-zeleni-telefon` | `tool` | `croatia` | `okolis` | `request` | tool; okolis |
| `sindikat-biciklista` | `organisation` | `croatia` | `promet`, `okolis` | `join` | organization; okolis |
| `zet-info` | `tool` | `zagreb` | `promet` | `inform` | tool; grad |
| `nacionalna-pristupna-tocka` | `data` | `croatia` | `promet`, `prostor` | `build` | dataset; none |
| `poslovna` | `tool` | `croatia` | `novac` | `inform` | tool; none |
| `north-data` | `tool` | `eu` | `novac` | `watch` | tool; none |
| `usporedi-cijene` | `tool` | `croatia` | `novac` | `inform` | tool; none |
| `arhium` | `tool` | `croatia` | `prostor` | `inform` | tool; none |
| `nema-dima` | `tool` | `croatia` | `drustvo` | `inform` | tool; none |
| `centar-za-mirovne-studije` | `organisation` | `croatia` | `drustvo` | `join`, `learn` | organization; prava |
| `eu-ai-act` | `reading` | `eu` | `digitalno`, `pravo` | `learn` | information; digitalno |
| `datareportal` | `data` | `eu` | `digitalno` | `build` | dataset; none |
| `imi` | `tool` | `eu` | `pravo` | `inform` | tool; none |
| `znanost-u-prolazu` | `community` | `croatia` | `drustvo` | `learn`, `join` | organization; none |
| `udruga-penkala` | `organisation` | `croatia` | `drustvo` | `learn`, `join` | organization; none |
| `zg-legalbot` | `tool` | `zagreb` | `pravo` | `inform` | tool; vlast,grad; region was `croatia` |
| `mrezapoint` | `tool` | `zagreb` | `drustvo` | `inform` | tool; grad; region was `croatia` |
| `zagreen` | `tool` | `zagreb` | `okolis`, `prostor` | `inform` | tool; okolis,grad; region was `croatia` |

### Counts per value

A listing counts for each value it carries. Values below 3 are in bold.

| Group | Counts |
|---|---|
| Domains | `vlast` 12, `digitalno` 10, `drustvo` 7, `prostor` 7, `novac` 6, `pravo` 5, `promet` 4, `okolis` 4 |
| Ways | `inform` 15, `build` 11, `watch` 9, `join` 9, `learn` 8, `request` 4 |
| Kinds (no minimum) | `tool` 26, `organisation` 10, `data` 6, `community` 2, `reading` 1 |
| Regions (no minimum) | `croatia` 30, `zagreb` 11, `eu` 4 |

*   **No value is below 3.** The two cross-topic listings (`portal-otvorenih-podataka`, `zagreb-smart-city`) carry `vlast` and `digitalno`, which raises those two counts.
*   `inform` is above the brainstorm's draft count (about 12) and `build` below it (about 14), because the brainstorm gave `build` to more listings. The curator decides in the batches.
*   `request` (4) is the closest to the minimum. `promet` and `okolis` (4 each) follow.
*   The new `novac` listings (Open Questions) raise the `novac` count to at least 10 in stage 2.
