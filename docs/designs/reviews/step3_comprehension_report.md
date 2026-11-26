# Stage 6: Comprehension Report

*   **Target:** docs/designs/taxonomy-and-content-refresh.md
*   **Ranges:** FeatureRange lines 1–423, DetailedRange lines 424–1004
*   **Reviewer:** egm-comprehension (no standard)

## What this proposes

*   **The taxonomy.** Two independent filter groups replace the 25 categories and 5 paths:
    *   8 data domains, at most 2 per listing;
    *   6 ways to act, 1–2 per listing.

    `kind` (5 values) replaces `type`. `region` (3 values) becomes a required, visible filter.
*   **Data and format.** The vocabularies move from Dart into four YAML files, and `catalog.json` goes to schema version 3.
*   **Website.** It gets the same filters as the app, through a small script that keeps the filter state in the URL query. Without JavaScript, the full catalog shows. Search uses Pagefind's JavaScript API.
*   **Headline.** A "Želim …" headline rotates through the ways.
*   **Delivery.**
    *   Stage 1 is three commits: build and data, app, website.
    *   Stage 2 is nine data-only batches. In each one the curator reviews every listing, rewrites its description and marks it `checked`. New budget and procurement listings are added.
*   **Build checks.** The build errors on bad data and warns when a value has fewer than 3 listings.

## How the existing system works, per this document

*   **Listings** carry `categories`, `paths` and `type`. The categories and paths are hardcoded in Dart, and the app resolves category labels while it parses.
*   **The website** (steps 1–2a) has search only, through the Pagefind default UI.
*   **The app** reads `catalog.json` version 2 and rejects only higher versions.
*   **The build** validates references and fingerprints `data/**` and `scripts/static/**`.
*   **The catalog** has 47 listings today. Three are event listings that this design removes or converts.

## Findings

1.  **C1, Major (lines 6, 14–17, 150, 448, 468).** The vocabulary values are not in the document.
    *   The 8 domain names, the voices of the 6 ways and the draft counts live only in `reviews/taxonomy_brainstorm_design.md`.
    *   As a result, "Zajednica" appears both as a way chip (CUJ 3, line 103) and as a kind name (line 478).
    *   **Fix:** inline the tables, or state that the linked file is normative.
2.  **C2, Major (lines 54, 182, 297, 960).** The description style rule is never defined here. Only the 80–140 character warning appears, and "timeless" (line 350) is undefined.
3.  **C3, Major (lines 222 and 624).** The script is loaded as `/filter.js`, but `site.py` copies `scripts/static/` to `site/static/`. The script would 404. **Verified by the orchestrator:** `site.py:162` and `base.html:11`. The path must be `/static/filter.js`.
4.  **C4, Major (lines 61, 77–79, 428, 784, 861, 879, 883–899).** Step 5 is not described.
    *   The document relies on the "Iz bilježaka" block, `Catalog.series` and `notes`, the "Viđeno na" block, `UnsupportedSchemaException` and `_legacyKeys`.
    *   Four files are edited "on top of step 5" without a stated baseline.
5.  **C5, Major (lines 277 and 817).** The filtering behaviour changes without being called out.
    *   Today the selected categories combine with AND, and selecting a path clears the categories.
    *   The new rule is OR within a group.
6.  **C6, Nit.** Terms are introduced out of order or never defined:
    *   `q` appears in the URL state only late;
    *   the mapping of Tema, Vrsta and Mjesto to domains, kinds and regions comes only at line 285;
    *   "voice" is undefined;
    *   line 242 doesn't say which voice the headline shows once a way is selected.
7.  **C7, Nit (lines 279, 391, 397).** "Option A" and the "mockup review" are used before they are defined, and the mockup is not linked.
8.  **C8, Nit (lines 145, 327).** DCAT-AP and its theme codes are neither defined nor linked, and nothing uses `dcat`.
9.  **C9, Nit (lines 4, 182, 236, 242).** The "My call:" markers leave it unclear whether those points are decided or still open.
10. **C10, Nit (lines 294, 306, 511).** Two rules are unstated:
    *   that the order within `domains` marks the primary domain ("first domain");
    *   when an informal group is `community` rather than `organisation`.
11. **C11, Nit (lines 284 and 678).** The app's desktop breakpoint is never given. The website switches at 1024 px.
12. **C12, Nit (lines 499 and 509).** `gong` and `srce-alati` are referenced without introduction.
13. **C13, Nit (lines 183, 224, 249).** If a stage 2 merge removes a vocabulary value, old shared URLs silently stop filtering on it.
