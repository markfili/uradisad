# Consolidated review: `docs/designs/data-contract-and-static-site.md`

*   **Mode:** Consolidated report, all rubrics, run on 2026-11-26.
*   **Stages:**
    *   5, Zoom Out → `zoom_out_report.md`
    *   6, Comprehension → `comprehension_report.md`
    *   7, Critic → `critic_report.md`
    *   8, Intermediate Zoom Out → `intermediate_zoom_out_report.md`
    *   9, Implementation Readiness → `implementation_readiness_report.md`
*   **Reviewers:** 9 fresh-context reviewers. Goldfish context: `CLAUDE.md`, `lib/widgets/source_card.dart`.

## Overall verdict

**Not ready to implement; revise first.** The direction holds up:
*   the root problem (one shareable page per event, with its own preview) passes both zoom-out stages;
*   the alternatives section was rated strong;
*   the codebase reviewer verified the file inventory and found no missed callers.

What fails:
*   two blockers, one of which is a recorded owner fact the reviewers didn't have;
*   a missing Risks section;
*   internal inconsistencies left over from mid-draft changes (hosting, filters, step numbers, moved paths);
*   an underspecified Python/site half that would force the implementer to make design decisions.

## Action items

### 🔴 Blocker

| # | Action | Notes |
| --- | --- | --- |
| C1 | **Record the install-base fact.** At the Rollout NFR (L350), state that the owner confirmed on 2026-11-26 that there are no active installs and no published Play release, and that the legacy files are therefore dropped on purpose. | Don't re-add legacy files (Stage 8 agrees; Alternative F already rejects them). The reviewers flagged it only because the document gave no basis. |
| C2 | **Screenshot filename comes from the OG cache.** `load.py` reads `image` from `og_metadata.json` (`<md5>.jpg`, where the hash is `md5` of the URL **plus a trailing newline**, per `fetch_og_data.sh:45`) and never recomputes it. A missing file means `image: ""` and the placeholder image. | The plan also says `.png` in places; the real files are `.jpg`. |

### 🟡 Major

| # | Action |
| --- | --- |
| C3 | **Add a short Risks & Mitigations section (≤4 rows):** (1) the hook is opt-in and bypassable, while Vercel deploys any push; (2) a bad push to `main` breaks both the site and the app feed; (3) the `schemaVersion` policy (a breaking change bumps the integer); (4) pinned Pagefind and dependency versions. |
| C4 | **Fingerprint:** define one complete input list:<br>• `scripts/build.py`, `scripts/catalog/**`, `scripts/templates/**`, `scripts/static/**`;<br>• `data/**` (minus `url_mapping.txt`);<br>• `assets/screenshots/`, `assets/fonts/`, `assets/icon/icon.png`;<br>• `vercel.json`, `scripts/requirements.txt`, `scripts/package-lock.json`, and the `SITE_URL` value.<br>Exclude outputs (`generatedAt`, Pagefind files). Replace both existing lists with it. Fallback if it can't stay accurate: drop the hook and rely on the Verification Plan. |
| C5 | **Committed Pagefind output** changes on every build and grows the repo. Decide: accept and note it, or not. (With local builds and no remote build step, it has to be committed for search to work.) |
| C6 | **The description rule is an intentional reversal of today's default** (OG wins today). State that. Add a one-time migration step: print an old-versus-new description diff for the 31 non-editorial listings and handle `description_source: og` entries. Soften "no visible change" (L52). |
| C7 | **Fix the internal inconsistencies:**<br>• Overview hosting line (L11);<br>• Goals "existing filters" → search only (L45);<br>• one step numbering everywhere (title, L13, L19, L56);<br>• replace "decision 1/3" with names;<br>• stale `assets/categories.json` (L160, L217);<br>• "latest 2–3" vs "3";<br>• "archive hidden" → "home block hidden";<br>• delete the Correction note (L35) and merge the duplicate bullets (L28–29). |
| C8 | **Specify the page contract:**<br>• per-page `<title>` and description rules and `og:type`;<br>• card fields;<br>• the "Viđeno na" markup;<br>• the search mount point;<br>• image URL patterns;<br>• absolute `og:image` resolution;<br>• an `og:image` size limit, with resizing to ≤1200 px wide;<br>• the default image in the asset list. |
| C9 | **Specify site generation:**<br>• icon resizing and padding;<br>• `site.webmanifest` fields;<br>• sitemap contents (no 404; archive included);<br>• behaviour with zero notes;<br>• year grouping. |
| C10 | **Paths and test setup.** `update.sh` stays in `scripts/` (`.venv/bin/python build.py`); the hook `cd`s to the repo root. Add a pytest config (`pythonpath = scripts`). Decide whether to reuse `scripts/suggest/.venv` or keep it separate, since it needs `anthropic`. |
| C11 | **App details:**<br>• `UnsupportedSchemaException` lives in `source_repository.dart`;<br>• "major" means the integer `schemaVersion`;<br>• a missing `generatedAt` means the cache is preferred only if the bundle also lacks it;<br>• exact old-key removal;<br>• the final `ActivismSource` field list;<br>• Groups 3 and 5 land in one commit. |
| C12 | **ID migration.** IDs are written by hand at migration and reviewed in the diff; collisions and empty slugs are resolved by the curator; validation rejects duplicate IDs and duplicate `url`. |
| C13 | **Implementation-plan precision.** List the dataclass fields (or reference the shape). State the merge rule inline. Give visual checks observable pass conditions (375 px viewport, menu collapses, favicon visible). Rewrite the whole `update.sh` header. |

### 🟢 Nit

| # | Action |
| --- | --- |
| C14 | **Writing style:**<br>• no contractions;<br>• remove hedges ("as far as known", "costs nothing", "a real obstacle");<br>• "then" (L207);<br>• vague "standard parts" (L50);<br>• rename the "No automatic tagging" non-goal;<br>• even horizontal rules;<br>• 4-space nesting at L205–206;<br>• make "Resolved" an H3 and move Open Questions after Alternatives. |
| C15 | **Small plan gaps:**<br>• a Create item for `site/.gitkeep`;<br>• record the Pagefind version;<br>• the "12-entry genitive month table";<br>• "in original case"; "unchanged";<br>• the Vercel MCP check as "Optional";<br>• the L539 antecedent. |
| C16 | **YAGNI trims, for the owner to decide:** drop `seenAt` from the Flutter model (the site still uses it), and fold `series.yaml` into a field while there's only one series. Keep `series`/`events` in `catalog.json`, which is cheap. |

### Considered and not adopted

*   **Re-adding legacy three-file output** (Stage 5 #2, Stage 7 B1 fix A). The owner confirmed there are no installs, and Alternative F rejects it.
*   **An enforcement check against previously published IDs** (Stage 7 M3). Stage 8 judged it over-complicated; it's replaced by C12.
*   **A full field table for listings** (Stage 6 #6). Point to `data/sources.yaml` and the `catalog.json` shape instead.
*   **Deferring search, About, icons, analytics and the app migration** (Stage 5 #1). The owner explicitly added these during drafting. Kept, but the owner may still re-scope.
*   **Building on Vercel instead of committing `site/`** (Stage 5 #3 fix). The owner chose local builds; C4's fallback (dropping the hook) is offered instead.

## Traceability matrix

| Raw finding | → Action |
| --- | --- |
| S5-1 scope vs root problem | Not adopted (owner choice); see the C16 trims |
| S5-2 app migration / installs | C1 |
| S5-3 fingerprint/hook gaps | C4, C3 |
| S5-4 second venv / Pillow reuse | C10 |
| S5-5 stale references | C7 |
| S5-6 YAGNI in app | C16 |
| S5-7 implementation detail in design | C13, C14 |
| S5-8, S6-12, S7 nits (Correction note) | C7 |
| S5-9, S6-3, IR-M4 hidden archive vs block | C7, C9 |
| S5-10 URL-keyed caches | C12, C2 |
| S5-11 image duplication | C8 |
| S6-1, S7 nit, ST nit "decision N" | C7 |
| S6-2, S7-M8 step numbering | C7 |
| S6-4, S7-M5, S8-3, IR-M5 fingerprint | C4 |
| S6-5, IR-B1, CD nit OG cache/MD5 | C2 |
| S6-6 field table | Not adopted; C11 lists the app fields |
| S6-7, S6-8, S6-9, S6-11, S6-13 | C14, C13, C10 |
| S6-10 `seenAt` in app | C16 |
| S7-B1 installs | C1 |
| S7-M1, S8-1 Risks section | C3 |
| S7-M2, S8-4, CD-M1 description rule | C6 |
| S7-M3 ID migration | C12 |
| S7-M4, S8 Pagefind committed | C5 |
| S7-M6, S7-M7 hosting line, filters goal | C7 |
| S7-M9, S7-M10 hedges | C14 |
| S7 nits (og:image size, validation, schema policy, redirects) | C8, C12, C3, C13 |
| IR-M1, IR-M3 templates, image URLs | C8 |
| IR-M2 site generation | C9 |
| IR-M6, IR-M7, IR-M8 app details and phasing | C11 |
| CD-M2, CD-M3 paths, pytest | C10 |
| ST-M1, ST-M2 dataclass fields, visual checks | C13 |
| IR/CD/ST nits | C15, C14 |
