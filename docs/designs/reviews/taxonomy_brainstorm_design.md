# HR AKTIVIZAM: taxonomy redo and content refresh (step 3)

*   **Author:** Marko Filipović
*   **Status:** For owner approval
*   **Date:** 2026-11-26
*   **Builds on:** [data-contract-and-static-site.md](data-contract-and-static-site.md) (steps 1, 2, 2a: done on branch `feature/static-site`). Earlier decisions: [reviews/concepts_brief.md](reviews/concepts_brief.md).

## Why

The 25 categories were invented by an earlier AI session and never checked. Two of them carry no signal ("information" is on 28 of 47 listings, "open_data" on 25), and 13 are used once or never. The five paths mix one action ("Pratim vlast") with four topics. The website launched with search only, because publishing this taxonomy as filters would have spread it further.

The catalog serves two audiences, and each needs its own way in:

*   **Civic hackers** (main audience) look for data on a subject. Research on 2026-11-26 found that open-data indexes, journalist surveys and data.gov.hr tag counts point the same way: hackers want budgets, procurement, company registers and ownership, assets, election results and spatial data. No portal publishes search logs.
*   **Citizens** (second audience) want something to do: find out, watch, ask, join, learn or build.

The descriptions are also uneven: some are curated, others are leftover marketing text or dated announcements. They are redone in the same pass, because the reclassification and the rewrite each require reading every listing.

## Goals

*   Two independent axes replace categories and paths:
    *   **data domains** (8 topics) for hackers;
    *   **ways to act** (6 verbs) for citizens.
*   `kind` (what the thing is) replaces `type`. `region` becomes a visible place filter.
*   The website gets filters, in the same layout as the app (option A below).
*   All listings get a description that follows one style rule, and a `checked` date.
*   The catalog gains listings for budgets and public procurement, the biggest gap against what hackers ask for.
*   Every vocabulary is data under `data/`, shipped in `catalog.json`. No taxonomy stays hardcoded in Dart.

## Non-goals

*   Resources and `uses` (step 4), notes in the app (step 5, being built in parallel on branch `feature/app-notes`), and the Play relaunch (step 6).
*   Technology tags.
*   A finer split of `tool` (26 listings).
*   Multi-language content. Everything user-facing stays Croatian.

## Anti-goals (failure even if it works)

*   A taxonomy nobody checked, again. Every assignment is reviewed by the curator.
*   Filters that hide most of the catalog behind empty or near-empty values. Every value must hold at least 3 listings at launch.
*   A rotating headline that moves under reduced motion, or chip labels that change while being read.

## Constraints

*   One curator, no backend, everything built locally and committed (see the step 1–2a design).
*   Nothing is pushed until steps 3–6 are all done.
*   The app has no installs, so the data format can change without a compatibility path.

## Approaches considered (website filtering)

| | Approach | Trade-off | Outcome |
|---|---|---|---|
| 1 | Pagefind's built-in filters | No new code, but results render as a search list, not the card grid. Matching option A needs a custom Pagefind UI anyway. | Rejected |
| 2 | **Small script on the home page**: every card carries its values as data attributes, and about 60 lines of JavaScript hide non-matching cards. Filter state lives in the URL query. | One more script on the site. Without JavaScript, the full catalog shows. | **Chosen by the owner** |
| 3 | One static page per filter value (`/zelim/pratiti/`, `/tema/novac/`) | No JavaScript and indexable, but no combinations, about 20 extra pages, and not option A's layout. | Rejected |
| 4 | Pure CSS (`:has()` with radio inputs) | No JavaScript, but one choice per group and no shareable filtered links. | Rejected by the owner |

The step 1–2a design said Pagefind is the only JavaScript besides analytics. This design changes that: the filter script is the third.

## Decisions

### Data domains (8)

At most 2 per listing. Organisations and communities use the same field for their topic of work. A listing that covers every topic (the national open data portal) has no domain. Each domain stores its DCAT-AP theme mapping; the 13 themes are not used directly, because agriculture and satellite data dominate them.

| ID | Name (chip) | DCAT-AP | Draft count |
|---|---|---|---|
| `vlast` | Vlast i izbori | GOVE | 10 |
| `novac` | Novac i tvrtke | ECON | 6, plus the new budget and procurement listings |
| `pravo` | Propisi i pristup informacijama | JUST | 5 |
| `prostor` | Prostor i karte | REGI | 8 |
| `okolis` | Okoliš i klima | ENVI, ENER | 4 |
| `promet` | Promet i mobilnost | TRAN | 5 |
| `drustvo` | Društvo i ljudska prava | SOCI, HEAL, EDUC | 8 |
| `digitalno` | Digitalno i otvoreni kod | TECH | 8 |

"Grad" is not a domain. Zagreb is a place, covered by `region`.

### Ways to act (6)

At most 2 per listing. Each way has a stable ID, one stable chip label, and three stored voices. `inform` is given only when reading or looking something up is the listing's main use, so it does not become a catch-all like the old "information" category.

| ID | Imperative | First person | Chip | Headline "Želim …" | Draft count |
|---|---|---|---|---|---|
| `inform` | Saznaj | Tražim informacije | Informacije | saznati | ~12 |
| `watch` | Prati odluke i novac | Pratim odluke i novac | Transparentnost | pratiti odluke i novac | ~9 |
| `request` | Zatraži i prijavi | Tražim odgovor | Zahtjevi i prijave | zatražiti odgovor | ~4 |
| `join` | Uključi se | Pridružujem se | Zajednica | se uključiti | ~9 |
| `learn` | Nauči | Učim | Edukacija | naučiti | ~5 |
| `build` | Izgradi nešto | Radim projekt | Podaci i alati (see below) | nešto izgraditi | ~14 |

`build` is the hacker's entry point. Its chip "Podaci i alati" names a kind of thing rather than an activity, unlike the other five. **My call:** keep it for now, and replace it if the curator picks a better noun during the content review ("Gradnja" and "Za programere" were considered).

### Kind (5) and place (3)

*   `kind`: `data` (Podaci), `tool` (Alat), `organisation` (Organizacija), `community` (Zajednica: informal groups such as Code for Croatia), `reading` (Za čitanje). Mapping from `type`:
    *   dataset → data;
    *   tool → tool;
    *   organization → organisation or community;
    *   information → reading.
*   `event` is not a kind. Events the curator attends become notes. The three current event listings change as follows:
    *   Bajsanje is removed (covered by Bajs statistika and Sindikat biciklista);
    *   GONG školica is folded into GONG, which gains the `learn` way;
    *   DEI 2026 is replaced by an SRCE listing.
*   `region` values are unchanged: `zagreb`, `croatia`, `eu`. They are shown as the place filter: Zagreb / Hrvatska / EU.

### Filter layout (option A, app and website)

*   **Above the list:**
    *   the rotating headline "Želim …", which cycles through the six headline voices and selects that way when tapped;
    *   search;
    *   one row of 6 way chips plus "Sve".
*   **Behind the list:** topic (Tema), kind (Vrsta) and place (Mjesto).
    *   On phone, they are behind a "Filteri" button with a count of active filters.
    *   On desktop, they are in a sidebar.
*   **Semantics:**
    *   Ways are single-select, like today's path row.
    *   Topic, kind and place are multi-select checkboxes. Values within one group combine with OR.
    *   Groups combine with AND.
    *   Search is applied on top of the filters. On the website, Pagefind's default result dropdown is replaced: the script asks Pagefind for the matching page URLs and shows only cards that match both the query and the filters, so search and filters narrow the same card grid. The app filters in memory, as today. **My call.**
*   **Reduced motion:** the headline is static, showing the first-person line of the selected way (or of `inform` when none is selected). Chip labels never rotate.
*   **Website:** the filter state is in the URL query (`?zelim=watch&tema=novac,promet&vrsta=data&mjesto=zagreb`), so a filtered view can be shared. Without JavaScript, all cards show and the filter controls are hidden.

### Data model

*   **New vocabulary files:**
    *   `data/domains.yaml` (id, name, description, DCAT-AP themes);
    *   `data/ways.yaml` (id, chip, imperative, first person, headline);
    *   `data/kinds.yaml` (id, name);
    *   `data/regions.yaml` (id, name).

    They replace `data/categories.json`.
*   **Listing fields:**
    *   `categories`, `paths` and `type` are removed;
    *   new: `domains` (0–2), `ways` (1–2), `kind` (required), and `checked` (ISO date, set when the curator approves the listing in a content batch);
    *   `checked` is hand-written in `data/sources.yaml` and optional during stage 1. It is shipped in `catalog.json`, and the website's listing page shows it as "Provjereno: <date>". The app ignores it. **My call.**
    *   `region` becomes required.
*   **`catalog.json`:**
    *   `schemaVersion` becomes 3, because fields are removed;
    *   the top-level `categories` is replaced by `domains`, `ways`, `kinds` and `regions` arrays.
*   **Validation additions:**
    *   unknown vocabulary IDs;
    *   more than 2 domains or ways;
    *   no way at all;
    *   a missing `kind` or `region`;
    *   a vocabulary value used by fewer than 3 listings, reported as a warning, not an error, so a new value can be introduced gradually. Stage 1 may ship with such warnings. By the end of stage 2 there are none: a value that cannot reach 3 listings is merged into its nearest neighbour, which the curator decides in the batch review. **My call.**
*   **App:**
    *   reads all vocabularies from `catalog.json`;
    *   `activism_path.dart` and the category classes are deleted;
    *   `filter_provider.dart` holds the selected way plus sets of domain, kind and region IDs.

### Description style rule

One sentence, 80–140 characters, present tense, saying what the listing is plus what you can do with it. No superlatives, no years, no dates. Curated text always wins over OG text; the build already enforces that.

### Delivery in two stages

1.  **Stage 1, structure.** Vocabulary files, the new listing fields with a first classification of all listings, validation, `catalog.json` v3, and the filters in the app and on the website. Old fields are removed in the same stage. When it ends, everything works with the new taxonomy and the old descriptions.
    *   **First classification:** no per-listing table exists yet. In stage 1, Claude drafts `domains`, `ways`, `kind` and `region` for every listing, from the descriptions and the draft counts above, and the curator reviews it as one diff. Stage 2 then revisits each listing in its batch. **My call.**
    *   **Event conversions happen in stage 1**, before the old fields are removed, because `event` has no `kind`: Bajsanje is removed, GONG školica is merged into GONG, and DEI 2026 becomes an SRCE listing. **My call.**
2.  **Stage 2, content.** Eight batches, one per domain, plus one batch for listings without a domain. In each batch, Claude drafts:
    *   descriptions under the style rule;
    *   domains, ways, kind and region;
    *   the event conversions;
    *   the new budget and procurement listings (in the `novac` batch).

    The curator reviews each batch as one diff. Approved listings get `checked: <date>`. After the last batch, every listing has a `checked` date, and every vocabulary value has at least 3 listings.

**Candidates for the new listings** (to be verified and drafted in stage 2): the public procurement portal (EOJN RH), the Ministry of Finance budget pages, the court registry (sudski registar), and the City of Zagreb budget pages.

## Left to the builder

*   The exact Flutter widgets for the bottom sheet, the sidebar and the headline animation (timing about 3 s per voice).
*   The script's structure and the data attribute names.
*   Ordering of chips and checkboxes: vocabulary file order.
*   How the website's listing pages show their domains and ways (chips linking to the filtered catalog, e.g. `/?tema=novac`).
*   Test coverage, following the existing pytest and Flutter test layout.
*   **Branch order (my call):** `feature/app-notes` (step 5, already in progress) is merged into `feature/static-site` first. Step 3 then builds on top of it, so the Flutter filters are written against the home layout that already has the "Iz bilježaka" block.
