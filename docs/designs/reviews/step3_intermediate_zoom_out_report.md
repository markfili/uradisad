# Intermediate Zoom Out Report (Stage 8)

**Target:** `/Users/marko/Development/flutter/projects/aktivizam/docs/designs/taxonomy-and-content-refresh.md` (full file)
**Mode:** REVIEW (report only)

## Reviewer Status

| Reviewer | Status |
| --- | --- |
| `egm-zoom-out` | completed |

## Conclusion

Taken together, the Stage 5-7 remedies would add more text and code than the problem needs. Apply Stage 5's cuts (Z1, Z2, Z4) first. Most critic findings then disappear. Do not build the critic's full Risks section.

## Findings

### I1 - Major - K6 conflicts with Z1 (lines 238-245, 97-99, 111, 624, 668)
- **Problem:** K6 asks for a pause button, pointerdown pause and a stop-after-one-cycle rule. That adds motion machinery to a feature the anti-goals (line 72) already treat as a risk. It also pulls in K21, K28 and C6.
- **Fix:** Take Z1. Show a static "Želim ..." sentence that follows the selected way, using `firstPerson`, or the first entry in `ways.yaml` when none is selected. Drop `headline` from ways, `want_headline.dart` rotation, its timer test and the JS timer. Rewrite CUJ 2 as "tap the Transparentnost chip" and delete CUJ 4's rotation clause.

### I2 - Major - K7 and Z2 agree, but notes must stay searchable (lines 233-236, 361-365, 655-663)
- **Fix:** Filter cards by title and description substring in the DOM, as the app does (line 277). That drops the debounce, the stale-response counter and the `#note-hits` list. Keep Pagefind default UI only on `/biljeske/` (the page already exists, site.py:138) and link to it from the home page. Add W5 to Alternatives as one short entry. This settles K20, because Pagefind stays the only third-party script.

### I3 - Major - K22 versus Z4 on `dcat` (lines 145, 190, 260, 456-463, 769)
- **Fix:** Take Z4. Keep `dcat` and domain `description` in the YAML only, and do not export or model them in Dart. `Domain` becomes a plain `VocabTerm`, and C8 (defining DCAT) mostly goes away.

### I4 - Major - K1 severity is inflated for a one-curator, unpushed repo
- **Fix:** Add a 4-bullet "Risks" paragraph using text the document already has:
  - the step 5 dependency;
  - renamed or merged IDs breaking shared URLs, accepted because nothing is published;
  - LLM drafting, controlled by diff review and `checked`;
  - `filter.js` using query values only to match known IDs, never as HTML.
- Skip the success check, the dead-link check and the table. Z2 removes the Pagefind-API risk.

### I5 - Major - K8 and C2 conflict with Z6 (lines 54, 181-184, 306)
- **Problem:** K8 wants a missing-`checked` warning and a length error, which adds validators and tests.
- **Fix:** State the style rule once, in prose: "timeless, one sentence, no dates or marketing wording". Delete the 80-140 warning and its three tests. Make "no warnings after the last batch" a manual line in the Verification Plan.

### I6 - Major - K3's count table has no data yet (lines 53, 181, 306)
- **Fix:** Apply the 3-listing minimum to domains and ways only. Exempt kinds and regions, since nothing can absorb `eu`. Stage 1's own warnings supply the counts at the curator gate, so no table is needed.

### I7 - Major - Z3's single gate fits K3 (lines 438, 306)
- **Fix:** Gate the four vocabulary files and the stage 1 warning counts. Say that classification is reviewed once, in stage 2, and that this is safe only because nothing ships before step 6.

### I8 - Major - C3 is a real bug (lines 222, 624)
- **Fix:** The script path must be `/static/filter.js`.

### I9 - Major - Z5 contradicts itself (lines 258-263 against items 30, 32, 35)
- **Fix:** Edit the Technical Plan to the `Vocabulary` wrapper that the Detailed Plan already uses.

### I10 - Major - C1 and K2 offer two fixes, and one is needed (lines 6, 150, 448)
- **Fix:** Do not inline the tables, because they would drift from the YAML once S1.1 creates the files. Drop "supersedes". State that the brainstorm's Decisions tables are normative until S1.1, then the YAML is the source. Fix the brainstorm's status line. Rename the "Zajednica" way chip or the kind label to end the duplicate (K5). Rename the `build` chip now (Z9), because S1.1 writes `ways.yaml`.

### I11 - Major - Three cheap one-sentence additions (lines 245, 265-277)
- K10: correct the schema rationale. The real case is `main` serving v2 to a v3 app, which the existing `fetchRemote` and `loadLocal` fallbacks already cover.
- C5 and K11: say that group rules change from AND to OR, and that a way never clears the panel. "Očisti filtre" clears everything.
- K4: a listing with no domain is hidden when any Tema box is ticked. Record this as a curator decision, with no new CUJ.

### I12 - Nit - Skip these
K9 (alternative D3), K13, K17, K23, K25 and Z10. The event deletions are forced by the required `kind`, so they cannot move to a separate commit.

### I13 - Nit - Duplicate stage 2 workflow (lines 953-975, Z8)
Keep one copy of the stage 2 workflow and replace the other with a pointer. Add one clause saying the first listed domain is the primary one (C10).

## Minimal remedy set

- Cut the rotating headline, Pagefind API search, exported `dcat` and `description`, and the 80-140 warning.
- Gate once, at the vocabulary files.
- Add a 4-line Risks note.
- Fix `/static/filter.js` and pick one app model.
- Add four one-sentence rules: the style rule, the filter semantics, the schema rationale and the no-domain behaviour.
- Make the brainstorm the normative companion, and resolve the duplicate "Zajednica" and `build` labels.
- Use one copy of the stage 2 workflow.
- Drop Detailed Plan test-name lists and similar detail (Z7).
