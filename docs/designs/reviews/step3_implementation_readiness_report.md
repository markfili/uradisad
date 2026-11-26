# Implementation Readiness Report (Stage 9)

**Target:** `docs/designs/taxonomy-and-content-refresh.md`, lines 424-1004 (from "## Detailed Implementation Plan" to the end). Earlier sections were read for context only.
**Mode:** REVIEW (report only, no fixes applied).

## Reviewer Status

| Reviewer | Status |
| --- | --- |
| `egm-implementation-readiness` | completed |
| `egm-codebase-details` | completed (step 5 claims on `feature/app-notes` were not checked) |
| `egm-style` | completed |

## Counts

Blocker: 5. Major: 14. Nit: 14. Total: 33.

Overall verdict: not ready for a zero-decision hand-off. The five Blockers are listed first.

## Blockers

### R1. Classification of the 47 listings is delegated, not specified (Blocker)
Source: implementation-readiness. Lines 438, 512, 957-969.
Problem: Stage 1 needs every listing mapped to domains, ways, kind and region. The plan only says Claude drafts them "aiming at the draft counts". It has no mapping table. It doesn't say how old `categories` map to `domains`, and it doesn't say what happens to a listing that fits no domain.
Fix: Say the curator-gated draft is the deliverable and give its inputs and procedure, or attach the mapping as an appendix. State that stage-1 `data/sources.yaml` is produced in a Claude session, not by code. Name the table the "counts" come from.

### R2. Pagefind result handling in the filter is under-specified (Blocker)
Source: implementation-readiness. Lines 232-237, 655-663.
Problem:
- The URL-to-ID mapping (`/izvori/<id>/`) doesn't say how trailing slash, `.html` or base path are handled.
- The plan doesn't say which `data()` fields are used.
- A hit that is both a note and a listing has no rule.
- "Search disabled" on import failure has no UI (disabled input, hidden input, or message).
Fix: Give the exact URL regex, the `data()` fields used, the rule for mixed hits and the fallback UI.

### R3. S1.2 is written against step 5 code that is not merged (Blocker)
Source: implementation-readiness. Line 428, items 32, 33, 43, 44.
Problem: Four files are edited "on top of step 5", but step 5 has not landed. Item 44 refers to a step 5 "Iz bilježaka" block whose widget and layout are unknown.
Fix: State that S1.2 is blocked until step 5 lands and that these items are re-planned then. Otherwise write them against the current code.

### R4. The script URL `/filter.js` would return 404 (Blocker)
Source: codebase-details. Lines 616-624.
Problem: The template loads `<script type="module" src="/filter.js">`, but `site.py:162` copies `scripts/static` to `out/static`. The script is served at `/static/filter.js`, so the filter never runs.
Fix: Use `/static/filter.js`. Add it to `test_expected_files` in `test_site.py`.

### R5. S1.1 leaves the app and `flutter test` broken (Blocker)
Source: codebase-details, implementation-readiness. Lines 435, 437-438.
Problem: After S1.1, `assets/catalog.json` is v3 and the bundled-asset test in `source_repository_test.dart` reads it. "Accepted because nothing is pushed" conflicts with the standard that each phase leaves the codebase stable and testable.
Fix: Merge S1.1 and S1.2 into one phase. Alternatively, regenerate only the site in S1.1 and keep `assets/catalog.json` at v2 until S1.2. If the exception stays, record it as deliberate.

## Major

### R6. Filter-state API leaves choices open (Major)
Source: implementation-readiness, codebase-details. Lines 810-817, 881-900, test 46.
Problem:
- `copyWith` can't clear a nullable `way` (`selectWay(null)` for "Sve").
- The plan doesn't say what `clearAll` resets (query too?) or whether `selectWay` keeps panel filters.
- The rename `searchQuery`/`setSearchQuery` to `query`/`setQuery` affects `main.dart` lines 132 and 158, but item 44 doesn't list it.
- Test 46's "unknown ID returns nothing for that group" is worded loosely against the OR-within-group rule.
Fix: Define the clear mechanism (sentinel or separate method). Define `clearAll` and `selectWay` precisely. List all callers of the renames, or keep the old names. Reword test 46.

### R7. `WantHeadline` is underspecified (Major)
Source: implementation-readiness, codebase-details. Lines 819-830, test 47.
Problem:
- The source of the ways list (`vocabularyProvider` can be null) and the loading state are not given.
- The rotation has no resume rule after focus or hover pause.
- It doesn't say whether the index is kept when a way is deselected.
- Test 47 needs an extra 300 ms pump for `AnimatedSwitcher`. It doesn't state fake-async timer behaviour or the reduced-motion check.
- Vocabulary injection in the widget test (for example a `ProviderScope` override) is not given.
Fix: State each behaviour and the test setup.

### R8. Bottom sheet, desktop sidebar and `main.dart` layout are thin (Major)
Source: implementation-readiness, codebase-details. Lines 285, 839-843, 885-899.
Problem:
- It is unclear whether the desktop sidebar also shows "Filteri (n)".
- The mobile chip-row padding, the provider read by "Prikaži (N)", and how `FilterPanel` reaches state are not stated.
- The `PillChip` selected-state API for the highlighted domain chip is not named.
- `DesktopHeader` (`desktop_layout.dart:125`) is the search field plus count, so the placement of `WantHeadline` is ambiguous.
- The mobile list drops `DataFreshnessBanner` and `Divider` (`main.dart:155`, `169`).
- `MobileFilterButton` needs `ref` but isn't declared a Consumer.
Fix: Write out the intended widget tree for desktop and mobile.

### R9. Home page markup, JS and CSS have gaps (Major)
Source: implementation-readiness, codebase-details. Lines 613-624, 665-681.
Problem:
- The final page order is unclear (existing `#search` div, filters, notes section, grid).
- No wrapper element is given for the two-column layout. `#filters` and the grid are separated by the notes section.
- The `data-*` attribute names on `#want` are not given, including the `first_person` text for reduced motion.
- Touch behaviour for hover pause is missing.
- The initial `hidden` state of `#filter-panel` on phone is missing.
Fix: Give the DOM structure, attribute names (for example JSON in `data-ways`), CSS selectors and touch rule.

### R10. S1.1/S1.3 split has dead links and unclear test ownership (Major)
Source: implementation-readiness. Lines 437-438, items 18, 29.
Problem: `listing.html` (S1.1) links to `/?tema=`, but the filter that handles it arrives in S1.3, so the links are dead for two commits. `test_site.py` additions cover both listing and home features, and the plan doesn't say which commit owns which. It doesn't say whether `index.html` still has the Pagefind UI after S1.1.
Fix: Assign each test and template change to one commit. State what S1.1 passes.

### R11. Validation and warnings are incomplete (Major)
Source: implementation-readiness, codebase-details. Lines 563-577, 603-606.
Problem:
- Duplicates in `domains` are not covered.
- A wrong YAML type for `region` or `kind`, and a scalar `domains: novac`, are not covered. `list("novac")` would split into characters.
- Empty vocabulary files and a malformed top-level key are only partly covered.
- The `Error` fields should be checked against `validate.py:11`.
- The order of warnings and the success line is not given, and neither is the wording of the "used by 0 listing(s)" warning.
Fix: Add the rules and messages.

### R12. Key order and migration tooling for `sources.yaml` unspecified (Major)
Source: implementation-readiness, codebase-details. Lines 513, 545, 554.
Problem: It doesn't say whether the migration reorders existing entries or whether YAML comments survive. The editing tool is not named (`yq`, `ruamel.yaml` or manual). `kind: str = ""` has a default but a missing kind is an error. It doesn't say if `Listing.region` changes type. The `socials` after `ways` order needs confirming against the current file.
Fix: Name the tool, the ordering policy and the type changes.

### R13. Existing `test_home_has_notes_block` will break (Major)
Source: codebase-details. Lines 726-757, item 29.
Problem: The test asserts `'id="search"'` (test line 59). The plan removes that div and the new input is `id="q"`.
Fix: Name the test in item 29 and change the assertion to `id="q"`.

### R14. More tests in `source_repository_test.dart` are tied to `catalog.v2` (Major)
Source: codebase-details. Lines 904-913.
Problem:
- 'a corrupt cache' (line 131) and 'a higher schemaVersion in the cache' (line 152) write `catalog.v2`. They would pass without testing anything after the key change.
- Line 172 asserts `catalog.v2` is not null.
- Lines 68 and 82 assert `local.categories`, which no longer exists.
- The plan mentions only the "old cache keys" test.
Fix: List all of these. Say whether the two "higher schemaVersion" tests keep `kSupportedSchemaVersion + 1`.

### R15. OG cache and screenshot pipeline do not behave as the plan assumes (Major)
Source: codebase-details. Lines 523-526, 955.
Problem: `fetch_og_data.sh` never prunes entries, so removing the three URLs needs a manual edit. `capture_screenshots.sh` re-captures every key on each run, so an edit made after `update.sh` gets the deleted JPEGs recreated. Each of the nine stage 2 runs re-screenshots all sites, which churns `assets/screenshots/` and the fingerprint.
Fix: State the order (edit `og_metadata.json` first, then run). Say whether stage 2 skips the screenshot step.

### R16. Domain descriptions are not supplied (Major)
Source: codebase-details. Lines 448-452.
Problem: Each of the 8 domains has "a one-sentence Croatian description" with no text.
Fix: Supply the 8 sentences, or state that the curator writes them and when.

### R17. Stage 2 batch text duplicates the content workflow and differs from it (Major)
Source: style. Lines 953-975 against 290-306.
Problem: The two versions differ. L295-299 has Claude flag dead listings and L961 doesn't. The approve, build and commit step and the "3 listings, merge into nearest neighbour" rule are worded twice.
Fix: Keep one description and link to it. The plan should list only batch order, commit message and end conditions.

### R18. Unmeasurable CSS requirements (Major)
Source: style. Lines 678-681.
Problem: "large text", "looks like underlined text", "about 220 px" and "Pico overrides some `hidden` cases" set no checkable value or name no rule.
Fix: Give concrete values and name the Pico rule.

### R19. Undefined or overloaded terms (Major)
Source: style. Lines 614, 668, 827, 844, 871, 509, 706.
Problem: "voice" is used without a definition. "checked" is both a verb (L509) and a field name.
Fix: Define "voice" once or name the field. Use "verified" for the verb.

## Nit

### R20. Unverified claims without commands (Nit)
Source: implementation-readiness. Lines 509, 516, 526, 698.
"No event note references these IDs" has no grep. `gong` is given a `learn` way at line 499 but its existence is not verified. The `og_metadata.json` cleanup (`jq`) and the `anthropic` pin removal have no commands. Name them.

### R21. Dart model change checks (Nit)
Source: implementation-readiness. Item 31.
Run `flutter analyze` after `build_runner`. Check every `region != null` use in `lib/` after the freezed `region` change to default `''`.

### R22. Item 49 "Create, moved" is ambiguous (Nit)
Source: all three. Line 949.
`docs/designs/reviews/taxonomy_brainstorm_design.md` already exists untracked. Say "already in place; commit in S1.1" and that `git mv` does not apply.

### R23. Line 987 grep misses a misspelling (Nit)
Source: implementation-readiness. Line 987.
The grep misses `activitsm_categories`. Add `activitsm`.

### R24. Verification plan gaps (Nit)
Source: implementation-readiness.
Add one test for the reproducible order of `data-ways` and one for the URL round trip with unknown IDs.

### R25. "Također u bilješkama" list includes non-note pages (Nit)
Source: codebase-details. Line 236.
`/o-projektu/` and `/privatnost/` carry `data-pagefind-body` (`about.html:3`, `privacy.html:3`). Filter by the `/biljeske/` prefix or rename the heading.

### R26. Named test and assertion details (Nit)
Source: codebase-details. Lines 719-720, 740, item 27.
"The paths test" is `test_unknown_path`. Item 27 should remove the `d["categories"][0]` assertion at `test_export.py:14`.

### R27. `load.py:82` builds `Catalog` positionally (Nit)
Source: codebase-details. Item 11.
Replacing `categories` with four lists breaks the call. Say to use keyword arguments.

### R28. Schema-version wording (Nit)
Source: codebase-details. Line 791.
With `!=`, the `UnsupportedSchemaException` message and the `source_repository.dart` docstrings (lines 10, 13, 59) that say "highest" and "newer" need updating.

### R29. Wording and subjective phrases (Nit)
Source: style. Lines 512, 698, 521, 435, 428, 663, 299, 966.
- L512: "the draft counts" is unclear, so link the table.
- L698: "does no harm" is subjective.
- L521: "orphan files" is jargon.
- L435: the passive "accepted" hides the actor, and the bullet holds two facts.
- L428: shorten to "re-read after the merge".
- L663: use "over `file://`".
- L299, L966: say where "notes in the chat" are recorded.

### R30. Repeated sentence on context (Nit)
Source: style. Lines 600-602.
"No new context" appears twice. Merge into one sentence.

### R31. "About 100 lines" is not a requirement (Nit)
Source: style, implementation-readiness. Lines 651, 665.
Delete it or state a limit such as "under 150 lines".

### R32. Heading and label consistency (Nit)
Source: style. Lines 445-946, 953.
Stage tags (S1.1-S1.3) appear on only some items, and `Type / Scope` labels repeat the heading. Promote "Stage 2 batches" to `###`. The `#stage-2-batches` anchor at L439 still works.

### R33. Boilerplate at the end (Nit)
Source: style. Lines 1002, 1004.
Remove the provenance comment and "*Drafted with EGM*" after approval.
