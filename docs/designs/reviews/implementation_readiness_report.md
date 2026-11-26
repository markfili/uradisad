# Stage 9: Implementation Readiness (DetailedRange, lines 356–697)

*   **Reviewers (fresh context):** egm-implementation-readiness and egm-codebase-details (both with `implementation-readiness-standard`), egm-style
*   **Goldfish context:** `CLAUDE.md`, `lib/widgets/source_card.dart`

**Verdict:** not ready. The Android side and the file inventory are accurate: the codebase reviewer verified every path and line reference and found no missed callers. The Python and site work (items 7–16) still leaves decisions to the implementer.

## Blocker

*   **IR-B1: screenshot filename rule unspecified (item 8, L427).**
    *   Facts from the codebase reviewer:
        *   `og_metadata.json` already stores `"image": "<md5>.jpg"`.
        *   `fetch_og_data.sh:45` computes it as `echo "$url" | md5`, which hashes the URL **plus a trailing newline**.
    *   Recomputing it in Python would produce filenames that don't match the screenshots.

    *Fix:* read `image` from the OG cache and don't recompute it. Say what happens when it's missing.

## Major

*   **IR-M1: templates described only by name (item 14).** *Fix:* add per-template fields, the markup for "Viđeno na", the search mount point and the menu, and the meta contract (title and description rule, `og:type`).
*   **IR-M2: open details in site generation (item 11).** *Fix:* specify:
    *   the icon resize method and padding;
    *   the `site.webmanifest` fields;
    *   what the sitemap contains (including 404 and the archive);
    *   the source of the year grouping.
*   **IR-M3: image URL patterns and absolute `og:image` resolution unspecified (item 11, L205–206).**
*   **IR-M4: behaviour with zero notes unclear.** The test says the "archive is hidden" while the design hides the home block. *Fix:* state whether `/biljeske/` renders and whether it's in the sitemap.
*   **IR-M5 / CD: fingerprint input list inconsistent and incomplete (items 12–13, L217).** It misses `build.py`, fonts, the icon and the screenshots; L217 has the stale `assets/categories.json`; and it doesn't say how `generatedAt` and the Pagefind output are treated.
*   **IR-M6: app details missing (item 28).** *Fix:* add:
    *   where `UnsupportedSchemaException` lives and how it's defined;
    *   that "major" means the integer `schemaVersion`;
    *   how `loadLocal` handles a missing `generatedAt`;
    *   the code that removes the old cache keys.
*   **IR-M7: final `ActivismSource` field set not listed** (`seenAt`, `by`, `region`, `socials`; `link` unchanged) (item 30).
*   **IR-M8: phasing.** Group 3 deletes `assets/sources.json` and the app breaks until Group 5 lands. *Fix:* Groups 3 and 5 land in one commit, or reorder them.
*   **CD-M1: the description rule is a reversal, but L427 reads as if unchanged** ("as `merge_sources.sh` does today"). *Fix:* state it as an intentional change, and add a migration step for `description_source: og` entries.
*   **CD-M2: script paths and working directory inconsistent.** `update.sh` (zsh) `cd`s into `scripts/` (lines 22–23), so repo-root paths inside it break. *Fix:* use `.venv/bin/python build.py` in `update.sh`; the hook should `cd` to the repo root and use root-relative paths.
*   **CD-M3: no pytest import config.** *Fix:* add `scripts/conftest.py` or `pytest.ini` with `pythonpath`; without it, `pytest scripts/tests` fails on `import catalog`.
*   **ST-M1: dataclass fields not listed (L410–415).** *Fix:* reference the Technical Plan shape, and state the merge rule inline rather than pointing to a deleted script.
*   **ST-M2: visual checks lack pass conditions (L675–680).** *Fix:* make them observable (e.g. a 375 px viewport).

## Nit

*   **ID slugs:** collisions and empty slugs should be resolved by hand by the curator.
*   **Pagefind:** pin the version and record it.
*   **`site/.gitkeep`:** referenced but never created. Add a Create item.
*   **`scripts/suggest/`:** imports `anthropic`, which isn't in `requirements.txt`. Say whether it keeps its own venv; one already exists.
*   **`update.sh` header:** rewrite the whole comment block.
*   **Style:**
    *   avoid contractions;
    *   "small month-name table" → "a 12-entry genitive month table";
    *   "as written" → "in original case";
    *   "is left alone" → "is unchanged";
    *   the hedged Vercel MCP paragraph;
    *   the unclear antecedent at L539.
