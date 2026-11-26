# Consolidated Review Report

- **Title:** EGM design review, consolidated findings
- **Target:** `docs/designs/taxonomy-and-content-refresh.md` (1004 lines)
- **Date:** 2026-11-26

## 1. Stages

| Stage | Report | Reviewer(s) | Status | Raw findings |
| --- | --- | --- | --- | --- |
| 5, initial zoom out | `zoom_out_report.md` | egm-zoom-out | completed | 10 (Z1-Z10): 0 Blocker, 5 Major, 5 Nit |
| 6, comprehension | `comprehension_report.md` | egm-comprehension | completed | 13 (C1-C13): 5 Major, 8 Nit (reports no Blocker) |
| 7, critic | `critic_report.md` | egm-design, egm-structural, egm-style | completed (style reviewer did not check cross-document claims) | 28 (K1-K28): 1 Blocker, 14 Major, 13 Nit |
| 8, intermediate zoom out | `intermediate_zoom_out_report.md` | egm-zoom-out | completed | 13 (I1-I13): 11 Major, 2 Nit; arbitrates conflicts |
| 9, implementation readiness | `implementation_readiness_report.md` | egm-implementation-readiness, egm-codebase-details, egm-style | completed (step 5 claims on `feature/app-notes` not checked) | 33 (R1-R33): 5 Blocker, 14 Major, 14 Nit |

Total raw findings: 97. Consolidated into 41 action items.

## 2. Verdict

The design is not ready for a zero-decision hand-off: there are 5 Blockers, including a script path that would 404, a stage 1 classification that is only delegated, and a dependency on unmerged step 5 code. Stage 8 shows that most of the Stage 5-7 remedies would add more text and code than the problem needs. Cutting the rotating headline, Pagefind API search, exported `dcat`/`description` and the 80-140 character warning removes or simplifies many findings. After the cuts and one-sentence rule additions, the design can be revised without structural change.

Where a Stage 7 remedy conflicts with a Stage 5 cut, this report follows the Stage 8 "Minimal remedy set". Items marked "Owner decision" have more than one defensible answer and the Stage 8 resolution is stated as a fact, not a ranking.

## 3. Action items

### 🔴 Blocker

#### A1. Script URL `/filter.js` returns 404
- **Problem:** The home template loads `<script type="module" src="/filter.js">`, but `site.py:162` copies `scripts/static/` to `site/static/`, so the file is served at `/static/filter.js`. The filter would never run. Verified by the orchestrator at `site.py:162` and `base.html:11`.
- **Fix:** Use `/static/filter.js`. Add the file to `test_expected_files` in `test_site.py`.
- **Affected:** lines 222, 616-624.
- **Sources:** C3, R4, I8.

#### A2. Stage 1 classification of the 47 listings is delegated, not specified
- **Problem:** The plan says Claude drafts domains, ways, kind and region "aiming at the draft counts". It gives no mapping from old `categories`/`paths`/`type`, no rule for a listing that fits no domain, and no named source for the counts.
- **Fix:** State that stage 1 `data/sources.yaml` is produced in a Claude session, not by code. Name its inputs (old categories, paths, type, and the brainstorm's Decisions tables as the source of the counts) and the procedure, or attach the mapping as an appendix. Give the rule for a listing with no fitting domain (see A9).
- **Affected:** lines 438, 512, 957-969.
- **Sources:** R1.

#### A3. S1.2 is written against step 5 code that is not merged
- **Problem:** Four files are edited "on top of step 5" (the "Iz bilježaka" block, `Catalog.series` and `notes`, "Viđeno na", `UnsupportedSchemaException`, `_legacyKeys`). Step 5 lives on the unmerged `feature/app-notes` branch, and the document never describes it, so the baseline is unknown. The step 5 dependency is also an unmitigated risk.
- **Fix:** State that S1.2 is blocked until step 5 lands and that items 32, 33, 43 and 44 are re-read against the merged code. Otherwise write them against the current code. Describe the step 5 baseline in one paragraph. Alternative D3 (build step 3 first, rebase step 5) is not added, per Stage 8 I12; the risk goes into the A10 note.
- **Affected:** lines 61, 77-81, 428, 784, 861, 879, 883-899; items 32, 33, 43, 44.
- **Sources:** R3, C4.

#### A4. S1.1 leaves the app and `flutter test` broken
- **Problem:** After S1.1, `assets/catalog.json` is v3, and the bundled-asset test in `source_repository_test.dart` reads it. "Accepted because nothing is pushed" conflicts with the standard that each phase leaves the codebase testable.
- **Fix:** Either merge S1.1 and S1.2 into one phase, or regenerate only the site in S1.1 and keep `assets/catalog.json` at v2 until S1.2. If the exception stays, record it as deliberate with the actor named.
- **Affected:** lines 435, 437-438.
- **Sources:** R5.

#### A5. Website search approach and Pagefind result handling
- **Problem:** The design plans custom use of the Pagefind JavaScript API (300 ms debounce, per-result fragment fetches, URL-to-ID mapping, stale-response handling). R2 found it under-specified: no URL regex for trailing slash, `.html` or base path; no `data()` fields named; no rule for a hit that is both a note and a listing; no UI for a failed import or a `--no-search` build. K7 notes that the simpler option (DOM filtering) is not weighed as an alternative and that the app matches only title and description while Pagefind matches whole-page text. K20 notes that "Pagefind is the only JavaScript" and the CLAUDE.md note are not marked as superseded.
- **Owner decision:** Search on the home page.
  - **Option 1, DOM substring search on title and description (Stage 8 I2, Z2).** Same rules as the app (line 277). No debounce, stale-response counter, `#note-hits` list or R2 gaps. Pagefind default UI stays only on `/biljeske/` (page exists, `site.py:138`), linked from the home page. Pagefind stays the only third-party script, so K20 is settled. Cost: home-page search no longer finds text from notes; a user must go to `/biljeske/`.
  - **Option 2, keep Pagefind API search.** Home-page search covers notes and listings in one box. Cost: the debounce, stale-response handling and fallback UI stay; R2 must be specified (URL regex, `data()` fields, mixed-hit rule, fallback UI); search differs from the app; the docs that say Pagefind is the only JavaScript must be listed for update.
  - Either way: add W5 to Alternatives with a short reason, and state the app/site search difference if any.
- **Affected:** lines 232-237, 277, 361-365, 655-663.
- **Sources:** R2, Z2, K7, K20, I2.

### 🟡 Major

#### A6. Rotating "Želim ..." headline
- **Problem:** The headline is built twice (JS and Dart) with pause, stop-on-select, reduced-motion and screen-reader rules and a widget test. The anti-goals (line 72) name motion as a risk. K6: hover/focus pause does not work on touch, CUJ 2 is a phone journey, hover/focus pause is not a WCAG 2.2.2 pause control, the reduced-motion text is unspecified and a tap could pick `inform`, which the user did not choose. R7: the Dart widget lacks a ways source for the null/loading case, a resume rule, index handling on deselect, the 300 ms `AnimatedSwitcher` pump and the vocabulary override in the test. K21: the reduced-motion fallback hardcodes `inform`. K28 and C6: unclear whether the "Želim" prefix and which voice show once a way is selected.
- **Owner decision:** Keep or drop the rotation.
  - **Option 1, static sentence (Stage 8 I1, Z1).** Show a static "Želim ..." sentence that follows the selected way (`firstPerson`), or the first entry in `ways.yaml` when none is selected. Drop `headline` from `ways.yaml`, `want_headline.dart` rotation, its timer test and the JS timer. Rewrite CUJ 2 as "tap the Transparentnost chip" and delete the rotation clause of CUJ 4. Settles K6, K21, K28, R7 and the touch part of R9. Cost: no motion to draw attention to the ways; the chip row is the only entry point.
  - **Option 2, keep the rotation as the curator's taste decision.** Record it as such. Cost: build and specify it twice. Requires K6 fixes (pause on pointerdown, an explicit pause button or stop after one cycle; exact static text and tap behaviour), K21 (first entry in `ways.yaml` or a `default` flag), R7 behaviours and test setup, and the K28 prefix rule.
- **Affected:** lines 97-99, 111, 238-245, 624, 668, 819-830; items 19, 37; tests 47.
- **Sources:** Z1, K6, K21, K28, R7, I1.

#### A7. Curator gate on the stage 1 classification
- **Problem:** Stage 1 gates a full classification diff (S1.1 gate, line 438) and stage 2 reviews every listing again (line 306). This contradicts the reason alternative D1 was rejected. `checked` is the only proof of human review.
- **Owner decision:** What the stage 1 curator gate covers.
  - **Option 1, gate the four vocabulary files and the stage 1 warning counts (Stage 8 I7, Z3).** The classification is a machine draft that only has to pass validation. Classification is reviewed once, in stage 2. Safe only because nothing ships before step 6; say so. Cost: a wrong classification can exist in the repo until stage 2 reaches that listing.
  - **Option 2, gate the full classification diff in stage 1 as written.** Reviewed twice (stage 1 and stage 2). Cost: double review effort for one curator; a wrong classification is caught earlier.
- **Affected:** lines 306, 438, 957-969.
- **Sources:** Z3, I7, K3 (counts at the gate).

#### A8. Export of `dcat` and domain `description`
- **Problem:** Nothing consumes `dcat` or `Domain.description`, yet both are exported and modelled in Dart. DCAT-AP and its theme codes are neither defined nor linked. R16: the plan promises "a one-sentence Croatian description" for each of the 8 domains but supplies no text.
- **Owner decision:** Whether to export them.
  - **Option 1, YAML only (Stage 8 I3, Z4).** Keep both in the YAML for documentation, do not export them or model them in Dart. `Domain` becomes a plain `VocabTerm`. C8 mostly goes away; add one line saying what DCAT-AP is. Cost: they are not available to the app or site later without a schema change.
  - **Option 2, export and use them.** State where each is displayed (K22). Define DCAT-AP and link it. Cost: more fields in `catalog.json` v3, the Dart model and tests for data no screen uses.
  - Either way: supply the 8 domain sentences, or state that the curator writes them and in which stage (R16).
- **Affected:** lines 145, 190, 260, 327, 448-463, 769; item 30.
- **Sources:** Z4, K22, C8, I3, R16.

#### A9. Listings with no domain when a Tema box is ticked
- **Problem:** A listing with zero domains never matches "at least one ticked value", so it disappears from the list as soon as any Tema box is ticked. The national open data portal is the brainstorm's own example.
- **Owner decision:** Behaviour for a listing with no domain.
  - **Option 1, hidden when any Tema box is ticked (Stage 8 I11).** Record as a curator decision in one sentence; no new CUJ. Cost: such listings are only reachable with no Tema filter.
  - **Option 2, matches every Tema selection.** Always visible. Cost: it appears under topics it does not belong to; needs a rule and a test.
  - **Option 3, an explicit "all topics" value.** Visible and labelled. Cost: a ninth value in the domain vocabulary and chips.
- **Affected:** lines 152, 227-228.
- **Sources:** K4, I11.

#### A10. Risks note is missing
- **Problem:** There is no Risks and Mitigations section. Stage 7 rated this a Blocker; Stage 8 (I4) lowers it, because the repo has one curator and nothing is pushed. Do not build the full table, success check or dead-link check.
- **Fix:** Add a short "Risks" paragraph with four bullets, using text the document already has: (1) the step 5 dependency (see A3); (2) renamed or merged vocabulary IDs break shared URLs, accepted because nothing is published (also covers C13); (3) LLM drafting of listings is controlled by diff review and `checked`; (4) `filter.js` uses `q` and `tema` values only to match known IDs, never as HTML. Place it before Alternatives.
- **Affected:** whole document; between lines 75 and 308; lines 61, 78-84, 224, 233-236, 296, 306.
- **Sources:** K1, I4, C13.

#### A11. Vocabulary values live only in the brainstorm
- **Problem:** The 8 domains, the ways and their voices, the kinds, regions, the `type`-to-`kind` mapping and the draft counts are only in `reviews/taxonomy_brainstorm_design.md`. The design says it "supersedes" the brainstorm (line 6) while depending on it, and the brainstorm's status is "For owner approval" and it contradicts itself on timing (its lines 160 and 161-166).
- **Fix (Stage 8 I10):** Do not inline the tables, because they would drift from the YAML after S1.1. Drop "supersedes". State that the brainstorm's Decisions tables are normative until S1.1, after which the YAML files are the source. Fix the brainstorm's status line and its timing contradiction.
- **Affected:** lines 6, 14-17, 21-24, 103, 150, 290-306, 351, 448, 468, 478.
- **Sources:** C1, K2, I10.

#### A12. Event listings and removal of referenced listings
- **Problem:** Stage 1 makes `kind` required and removes `type`, but the three `type: event` listings (Bajsanje, GONG školica, DEI 2026) have no valid `kind`; their conversion appears only inside the A6 rejection text. ZG LegalBot is referenced by `data/events/zgbit-12.yaml`, so removing it breaks the build and removes the published `/izvori/<id>/` URL. These deletions cannot move to a separate commit (Stage 8 I12).
- **Fix:** Put the event conversions explicitly in S1.1. State the removal procedure for listings that events reference (update the note; say whether a redirect is needed). Add the grep that shows no event note references the removed IDs (see A38).
- **Affected:** lines 84, 150, 306, 509, 516, 526.
- **Sources:** K2, Z10 (dropped as a separate commit; see matrix).

#### A13. Duplicate labels and inconsistent terminology
- **Problem:** "Zajednica" is both the `join` way chip (CUJ 3, line 103) and the `community` kind label (line 478). The `build` chip "Podaci i alati" overlaps the kinds "Podaci" and "Alat", weakening "two independent axes". One concept has several names (domain/topic/Tema; way/verb/path/chip; kind/type/Vrsta; region/place/Mjesto), and "verbs" is wrong for noun chips.
- **Fix (Stage 8 I10):** Rename the "Zajednica" way chip or the kind label. Rename the `build` chip now, before S1.1 writes `ways.yaml`. Add one table (id, UI label, URL parameter, English prose term) and use only those terms. Settle the "Podaci" open question before stage 1 ships.
- **Affected:** lines 14-19, 48, 83, 93, 99, 103, 150, 213-214, 285, 478.
- **Sources:** K5, Z9, I10, C6.

#### A14. Description style rule and the length warning
- **Problem:** The style rule is never defined ("timeless", line 350, and the 80-140 warning only). Goals conflict with a build that only warns ("no warnings at the end", "the build checks this"; nothing is enforced). The 80-140 warning needs three tests and an enforcement mechanism. Stage 7 (K8) wanted an error and a missing-`checked` warning, which adds validators and tests.
- **Fix (Stage 8 I5):** State the rule once, in prose: "timeless, one sentence, no dates or marketing wording". Delete the 80-140 warning and its three tests. Make "no warnings after the last batch" a manual line in the Verification Plan. Do not add the missing-`checked` warning or the length error.
- **Affected:** lines 54, 56, 160, 164-184, 297, 350, 960; items 12, 15.
- **Sources:** C2, K8, Z6, I5.

#### A15. The "at least 3 listings per value" rule
- **Problem:** No per-value counts exist, `information`/`reading` and `okolis`/`request` are near the threshold, and "merge into nearest neighbour" is meaningless for `region` (nothing absorbs `eu`).
- **Fix (Stage 8 I6):** Apply the 3-listing minimum to domains and ways only. Exempt kinds and regions. Do not add a count table; the stage 1 warnings supply counts at the curator gate (see A7). Define "nearest neighbour" and "near-empty" (below 3 listings).
- **Affected:** lines 53, 72-73, 150, 181, 306.
- **Sources:** K3, I6.

#### A16. App model contradicts itself
- **Problem:** The Technical Plan puts four lists on `Catalog` (lines 258-263), while the Detailed Plan uses a `Vocabulary` wrapper with `vocabularyProvider` (items 30, 32, 35).
- **Fix (Stage 8 I9):** Edit the Technical Plan to the `Vocabulary` wrapper.
- **Affected:** lines 258-263; items 30, 32, 35.
- **Sources:** Z5, I9.

#### A17. Filter semantics change is not called out
- **Problem:** Today the selected categories combine with AND and selecting a path clears categories. The new rule is OR within a group and AND across groups. The document does not say whether a way clears group filters or whether "Očisti filtre" resets the way.
- **Fix (Stage 8 I11):** Add one sentence: group rules change from AND to OR, a way never clears the panel filters, and "Očisti filtre" clears everything. Note the behaviour change and its test impact.
- **Affected:** lines 271-277, 285, 817.
- **Sources:** C5, K11, I11.

#### A18. Filter-state API leaves choices open
- **Problem:** `copyWith` cannot clear a nullable `way` (`selectWay(null)` for "Sve"). `clearAll` and `selectWay` behaviour is not defined (does `clearAll` reset the query?). Renaming `searchQuery`/`setSearchQuery` to `query`/`setQuery` affects `main.dart` lines 132 and 158, but item 44 does not list them. Test 46's "unknown ID returns nothing for that group" is loosely worded against the OR-within-group rule.
- **Fix:** Define the clear mechanism (sentinel or a separate method). Define `clearAll` and `selectWay` using the A17 rules. List all callers of the renames, or keep the old names. Reword test 46.
- **Affected:** lines 810-817, 881-900; items 44, 46.
- **Sources:** R6.

#### A19. Schema version rejection rationale
- **Problem:** The stated reason (a cached v2 catalog parsing with empty domains) does not hold, because the cache key changes to `catalog.v3`. The real case is `main` serving a v2 file to a v3 app. The link to `fetchRemote` (keep cached data) and `loadLocal` (fall back to the bundle) is missing. With `!=`, the `UnsupportedSchemaException` message and the `source_repository.dart` docstrings (lines 10, 13, 59) that say "highest" and "newer" need updating.
- **Fix (Stage 8 I11):** Correct the reason in one sentence and reference the existing fallbacks. Update the exception message and docstrings.
- **Affected:** lines 265-268, 791.
- **Sources:** K10, I11, R28.

#### A20. Open Questions section placement and CUJ 1
- **Problem:** The section sits before the CUJs; the sibling design puts it after Alternatives. It holds a decided item (the build chip label) and a work item (the budget and procurement listings). CUJ 1 promises the procurement portal, which does not yet exist as a listing.
- **Fix:** Move the section after Alternatives and keep only real open items. Reword CUJ 1 or mark its dependency on the `novac` batch.
- **Affected:** lines 81-85, 93.
- **Sources:** K12.

#### A21. Overview A7 contradicts the filter layout
- **Problem:** A7 says four filter groups sit behind one button; only three (Tema, Vrsta, Mjesto) do, and the way chips are a separate row. "Ways in" reuses a defined term as plain English.
- **Fix:** Write "Three filter groups sit behind one button, next to the way chips", and use "entry points".
- **Affected:** lines 214, 285, 355-356.
- **Sources:** K14.

#### A22. Unsupported evidence claims
- **Problem:** "Among the subjects asked for most" and "point the same way" cite no sources or counts.
- **Fix:** Cite them, move them to an appendix, or label them as the curator's judgment.
- **Affected:** lines 31-34, 37.
- **Sources:** K15.

#### A23. Stage 2 workflow is described twice
- **Problem:** Lines 290-306 and 953-975 describe the workflow with different step order. The lines 295-299 version has Claude flag dead listings; line 961 does not. The approve-build-commit step and the "3 listings, merge into nearest neighbour" rule are worded twice. The rule that the first listed domain is the primary domain is never stated.
- **Fix (Stage 8 I13):** Keep one copy and replace the other with a pointer. The plan lists only batch order, commit message and end conditions. Add one clause that the first listed domain is the primary one.
- **Affected:** lines 290-306, 294, 953-975.
- **Sources:** Z8, R17, I13, C10 (first-domain clause).

#### A24. App widget tree, sidebar and `main.dart` layout are thin
- **Problem:** Unclear whether the desktop sidebar also shows "Filteri (n)". Mobile chip-row padding, the provider read by "Prikaži (N)", and how `FilterPanel` reaches state are not stated. The `PillChip` selected-state API for the highlighted domain chip is not named. `DesktopHeader` (`desktop_layout.dart:125`) is the search field plus count, so the placement of the headline widget is ambiguous. The mobile list drops `DataFreshnessBanner` and `Divider` (`main.dart:155`, `169`). `MobileFilterButton` needs `ref` but is not declared a Consumer.
- **Fix:** Write out the intended widget tree for desktop and mobile (after the A6 decision). Name the `PillChip` API and the Consumer.
- **Affected:** lines 285, 839-843, 885-899.
- **Sources:** R8.

#### A25. Home page markup, JS and CSS gaps
- **Problem:** The final page order is unclear (existing `#search` div, filters, notes section, grid). No wrapper element is given for the two-column layout, since `#filters` and the grid are separated by the notes section. The `data-*` attribute names on `#want` are not given. The initial `hidden` state of `#filter-panel` on phone is missing. CSS requirements are not checkable: "large text", "looks like underlined text", "about 220 px", and "Pico overrides some `hidden` cases" name no value or rule. Touch behaviour for hover pause applies only if A6 keeps the rotation.
- **Fix:** Give the DOM structure, attribute names, CSS selectors with concrete values, the Pico rule by name and the initial hidden state.
- **Affected:** lines 613-624, 665-681.
- **Sources:** R9, R18.

#### A26. S1.1/S1.3 split: dead links and test ownership
- **Problem:** `listing.html` (S1.1) links to `/?tema=`, but the filter arrives in S1.3, so the links are dead for two commits. `test_site.py` additions cover both listing and home features without a stated owner commit. It is unclear whether `index.html` still has the Pagefind UI after S1.1.
- **Fix:** Assign each test and template change to one commit. State what S1.1 passes.
- **Affected:** lines 437-438; items 18, 29.
- **Sources:** R10.

#### A27. Validation and warnings are incomplete
- **Problem:** Not covered: duplicates in `domains` (and other lists), a wrong YAML type for `region` or `kind`, a scalar `domains: novac` (`list("novac")` would split into characters), empty vocabulary files, a malformed top-level key. The `Error` fields should be checked against `validate.py:11`. The order of warnings and the success line, and the wording of "used by 0 listing(s)", are not given. A future `checked` date is not rejected (K23, otherwise skipped per I12).
- **Fix:** Add the rules and messages. Keep to errors for data shape; no new advisory warnings (A14).
- **Affected:** lines 168-177, 563-577, 603-606.
- **Sources:** R11, K23 (partly; see matrix).

#### A28. `sources.yaml` migration tooling and key order
- **Problem:** The plan does not say whether the migration reorders existing entries or whether YAML comments survive, and does not name the editing tool (`yq`, `ruamel.yaml` or manual). `kind: str = ""` has a default but a missing kind is an error. It does not say whether `Listing.region` changes type. The `socials` after `ways` order needs confirming against the current file.
- **Fix:** Name the tool, the ordering policy and the type changes.
- **Affected:** lines 513, 545, 554.
- **Sources:** R12.

#### A29. Existing `test_home_has_notes_block` will break
- **Problem:** The test asserts `'id="search"'` (test line 59). The plan removes that div and the new input is `id="q"`.
- **Fix:** Name the test in item 29 and change the assertion to `id="q"`.
- **Affected:** lines 726-757; item 29.
- **Sources:** R13.

#### A30. More `source_repository_test.dart` tests are tied to `catalog.v2`
- **Problem:** The tests 'a corrupt cache' (line 131) and 'a higher schemaVersion in the cache' (line 152) write `catalog.v2` and would pass without testing anything after the key change. Line 172 asserts `catalog.v2` is not null. Lines 68 and 82 assert `local.categories`, which no longer exists. The plan mentions only the "old cache keys" test.
- **Fix:** List all of these. Say whether the two "higher schemaVersion" tests keep `kSupportedSchemaVersion + 1`.
- **Affected:** lines 904-913.
- **Sources:** R14.

#### A31. OG cache and screenshot pipeline do not behave as assumed
- **Problem:** `fetch_og_data.sh` never prunes entries, so removing the three URLs needs a manual edit of `og_metadata.json`. `capture_screenshots.sh` re-captures every key on each run, so an edit made after `update.sh` gets the deleted JPEGs recreated. Each of the nine stage 2 runs re-screenshots all sites, which churns `assets/screenshots/` and the fingerprint.
- **Fix:** State the order (edit `og_metadata.json` first, then run). Say whether stage 2 skips the screenshot step.
- **Affected:** lines 523-526, 955.
- **Sources:** R15.

#### A32. Undefined or overloaded terms
- **Problem:** "Voice" is used without a definition (lines 614, 668, 827, 844, 871). "checked" is both a verb (line 509) and a field name. "Provjereno" is undefined: it could mean the description, the link or the classification. If A6 drops the rotation, most "voice" uses reduce to `firstPerson`.
- **Fix:** Define "voice" once or name the field. Use "verified" for the verb. State what "Provjereno" covers.
- **Affected:** lines 509, 614, 668, 706, 827, 844, 871; K8 locations 54, 56.
- **Sources:** R19, K8 (Provjereno part).

### 🟢 Nit

#### A33. Detailed Plan altitude
- **Problem:** It pins function names, every test name, notifier methods, key orders and "about 100 lines". "About 100 lines" is not a requirement.
- **Fix (Stage 8 minimal set):** Describe interfaces and behaviour; shrink items 26-29 and 46-47; delete the line count or state a limit such as "under 150 lines".
- **Affected:** items 26-29, 46-47; lines 651, 665.
- **Sources:** Z7, R31.

#### A34. Layout option naming and decision markers
- **Problem:** "Option A/B/C" is used before it is defined, the mockup is not linked, and it collides with A1-A7. "My call:" markers leave unclear whether points are decided or open, and it is an informal label.
- **Fix:** Rename the layout options (for example L-A) with one defining line and link the mockup. Use "Decision:" with a rationale.
- **Affected:** lines 4, 160, 177, 182, 236, 242, 279, 285, 306, 388-400.
- **Sources:** K16, C7, K18, C9.

#### A35. Unstated rules and late-defined terms
- **Problem:** `q` appears in the URL state late; the mapping of Tema, Vrsta and Mjesto to domains, kinds and regions comes only at line 285; the rule for when an informal group is `community` rather than `organisation` is unstated (lines 294, 306, 511); the app's desktop breakpoint is never given (website uses 1024 px); `gong` and `srce-alati` are referenced without introduction (lines 499, 509).
- **Fix:** Define terms before first use, state the rules and breakpoint, introduce `gong` and `srce-alati`.
- **Affected:** lines 284-285, 294, 306, 499, 509, 511, 678.
- **Sources:** C6, C10, C11, C12.

#### A36. Accessibility and count semantics of filters
- **Problem:** "Filteri (n)" count semantics are undefined (does the way chip count?). The result count and "Nema rezultata" have no `aria-live` or `role=status` requirement.
- **Fix:** Define the count and add the requirement.
- **Affected:** lines 214, 231, 285.
- **Sources:** K24.

#### A37. Wording cleanup
- **Problem:** Jargon and subjective phrasing: "EGM draft complete; review pending" (line 4), "carry little signal", "dead end", "spread it further", "invented... nobody checked" (lines 28, 31, 43), "calm", "overload", "common directory layout" (lines 333, 355, 399), "a few more characters" (182), "does no harm" (698), "orphan files" (521), passive "accepted" (435), "owner" versus "curator" (380, 394, 400), "notes in the chat" (299, 966), "the draft counts" (512), "launched with search only" versus "nothing is pushed" (40, 78), a misaligned cross-reference to line 71 (327), repeated "No new context" (600-602), `file://` wording (663), the W3 and L2 rationales that rest on "the owner chose" (380, 400), and end boilerplate (1002, 1004).
- **Fix:** Replace with precise wording, for example "Draft; awaiting review", "generated by an earlier AI session without curator review"; give the affected-listing count at line 42; add technical reasons beside W3 and L2; use one term for owner/curator; merge the repeated sentence; remove the provenance comment and "Drafted with EGM" after approval.
- **Affected:** lines listed above.
- **Sources:** K26, K27, K19, R29, R30, R33.

#### A38. Unverified claims and missing verification commands
- **Problem:** "No event note references these IDs", the `gong` way, the `og_metadata.json` cleanup (`jq`) and the `anthropic` pin removal have no commands (lines 509, 516, 526, 698). After the freezed `region` change to default `''`, every `region != null` use in `lib/` must be checked, and `flutter analyze` run after `build_runner`. The grep at line 987 misses `activitsm_categories`. Verification gaps: no test for the reproducible order of `data-ways` and none for the URL round trip with unknown IDs.
- **Fix:** Name the commands, add `activitsm` to the grep, add the two tests (the `data-ways` test only if A6/A25 keep that attribute).
- **Affected:** lines 509, 516, 526, 698, 987; item 31.
- **Sources:** R20, R21, R23, R24.

#### A39. Item 49 wording
- **Problem:** "Create, moved" is ambiguous; `docs/designs/reviews/taxonomy_brainstorm_design.md` already exists untracked, so `git mv` does not apply.
- **Fix:** Say "already in place; commit in S1.1".
- **Affected:** line 949; item 49.
- **Sources:** R22.

#### A40. Python and test details
- **Problem:** The "Također u bilješkama" list includes non-note pages (`/o-projektu/`, `/privatnost/` carry `data-pagefind-body`, `about.html:3`, `privacy.html:3`). "The paths test" is `test_unknown_path`. Item 27 should remove the `d["categories"][0]` assertion at `test_export.py:14`. `load.py:82` builds `Catalog` positionally, which breaks when `categories` is replaced.
- **Fix:** Filter by the `/biljeske/` prefix or rename the heading; name the test and assertion; use keyword arguments for `Catalog`. The first point applies only if A5 keeps Pagefind on the home page.
- **Affected:** lines 236, 719-720, 740; items 11, 27.
- **Sources:** R25, R26, R27.

#### A41. Heading and label consistency
- **Problem:** Stage tags (S1.1-S1.3) appear on only some items; `Type / Scope` labels repeat the heading. "Stage 2 batches" should be `###`.
- **Fix:** Apply stage tags to all items, promote the heading; the `#stage-2-batches` anchor at line 439 still works.
- **Affected:** lines 439, 445-946, 953.
- **Sources:** R32.

## Counts

Blocker 5 (A1-A5), Major 27 (A6-A32), Nit 9 (A33-A41). Total 41. Owner decisions: A5, A6, A7, A8, A9.

## 4. Traceability matrix

| Raw ID | Action item / disposition |
| --- | --- |
| Z1 | A6 |
| Z2 | A5 |
| Z3 | A7 |
| Z4 | A8 |
| Z5 | A16 |
| Z6 | A14 |
| Z7 | A33 |
| Z8 | A23 |
| Z9 | A13 |
| Z10 | dropped: Stage 8 I12; event deletions are forced by the required `kind`, so they cannot move to a separate commit (conversions captured in A12) |
| C1 | A11 |
| C2 | A14 |
| C3 | A1 |
| C4 | A3 |
| C5 | A17 |
| C6 | A13, A35 |
| C7 | A34 |
| C8 | A8 |
| C9 | A34 |
| C10 | A23 (first domain), A35 (informal group) |
| C11 | A35 |
| C12 | A35 |
| C13 | A10 |
| K1 | A10 (severity lowered by I4) |
| K2 | A11, A12 |
| K3 | A15, A7 |
| K4 | A9 |
| K5 | A13 |
| K6 | A6 |
| K7 | A5 |
| K8 | A14, A32 |
| K9 | dropped: Stage 8 I12 (alternative D3 not added); the risk is in A3 and A10 |
| K10 | A19 |
| K11 | A17 |
| K12 | A20 |
| K13 | dropped: Stage 8 I12 (diagram changes skipped) |
| K14 | A21 |
| K15 | A22 |
| K16 | A34 |
| K17 | dropped: Stage 8 I12 (run-in labels left as is) |
| K18 | A34 |
| K19 | A37 |
| K20 | A5 |
| K21 | A6 |
| K22 | A8 |
| K23 | dropped: Stage 8 I12; the duplicate-in-list rule is retained through R11 in A27 |
| K24 | A36 |
| K25 | dropped: Stage 8 I12 (canonical and preview behaviour of filtered URLs not added) |
| K26 | A37 |
| K27 | A37 |
| K28 | A6 |
| I1 | A6 |
| I2 | A5 |
| I3 | A8 |
| I4 | A10 |
| I5 | A14 |
| I6 | A15 |
| I7 | A7 |
| I8 | A1 |
| I9 | A16 |
| I10 | A11, A13 |
| I11 | A17, A19, A9 |
| I12 | dropped: it is the skip list; applied to K9, K13, K17, K23, K25 and Z10 above |
| I13 | A23 |
| R1 | A2 |
| R2 | A5 |
| R3 | A3 |
| R4 | A1 |
| R5 | A4 |
| R6 | A18 |
| R7 | A6 |
| R8 | A24 |
| R9 | A25 |
| R10 | A26 |
| R11 | A27 |
| R12 | A28 |
| R13 | A29 |
| R14 | A30 |
| R15 | A31 |
| R16 | A8 |
| R17 | A23 |
| R18 | A25 |
| R19 | A32 |
| R20 | A38 |
| R21 | A38 |
| R22 | A39 |
| R23 | A38 |
| R24 | A38 |
| R25 | A40 |
| R26 | A40 |
| R27 | A40 |
| R28 | A19 |
| R29 | A37 |
| R30 | A37 |
| R31 | A33 |
| R32 | A41 |
| R33 | A37 |
