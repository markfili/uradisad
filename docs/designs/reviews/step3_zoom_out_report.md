# Stage 5: Initial Zoom Out Report

*   **Target:** docs/designs/taxonomy-and-content-refresh.md (full file, lines 1–1004)
*   **Reviewer:** egm-zoom-out (zoom-out-standard)
*   **Conclusion:** pass with changes. No Blockers.

The context is sufficient. The root problem (two audiences, a poor taxonomy) is addressed at the right layer, with data-driven vocabularies. Reuse of `_check_ids`, `hr_date`, `PillChip` and the fingerprint inputs is confirmed.

## Major

1.  **Z1. The rotating headline is the most expensive non-essential feature** (lines 238–245, items 19 and 37).
    *   **Problem:** it is built twice, in JS and in Dart, with pause, stop-on-select, reduced-motion and screen-reader rules plus a widget test. The anti-goals themselves list motion as a failure mode, and the chip row already gives citizens the ways entry point.
    *   **Fix:** ship a static "Želim …" sentence that follows the selected way (`firstPerson`, or `inform` when none is selected), and defer rotation. This also drops the `headline` voice everywhere. If rotation stays, record it as the curator's taste decision.
2.  **Z2. Website search re-plumbs Pagefind in the most complex way available** (lines 233–236, item 19).
    *   **Fix:** filter cards by title and description substring in the DOM (about 45 cards), as the app does. That gives the same rules on both platforms and needs no debounce or stale-response counter. Keep Pagefind for notes only, through its default UI on `/biljeske/` or a link to it.
3.  **Z3. The first classification is reviewed twice by the curator** (lines 438 and 306, plus the S1.1 gate).
    *   **Problem:** stage 1 gates a full classification diff, and stage 2 reviews every listing again. This contradicts the reason D1 was rejected.
    *   **Fix:** the stage 1 classification is a machine draft that only has to pass validation. Gate only the 4 vocabulary files. `checked` is the only proof of human review. State that this is acceptable only because nothing ships before step 6.
4.  **Z4. Unused data is shipped** (lines 145, 190, 456–463, item 30).
    *   **Problem:** nothing consumes `dcat` or `Domain.description`.
    *   **Fix:** keep both in the YAML for documentation, but don't export them or model them in Dart.
5.  **Z5. The app model contradicts itself** (lines 258–263 versus items 30 and 32).
    *   **Problem:** the Technical Plan puts four lists on `Catalog`, while the Detailed Plan uses a `Vocabulary` wrapper with `vocabularyProvider`.
    *   **Fix:** pick one.

## Nit

6.  **Z6. Warnings and enforcement** (lines 164–184, items 12 and 15). Either drop the 80–140 description-length warning or keep it purely advisory. "Stage 2 ends with no warnings" is not enforced anywhere: add a `--strict` flag or a test that runs on the real data.
7.  **Z7. Altitude drops in the Detailed Plan.** It pins function names, every test name, notifier methods, key orders and "about 100 lines". Describe interfaces and behaviour instead, and shrink items 26–29 and 46–47.
8.  **Z8. The stage 2 workflow is described twice** (lines 290–306 and 953–975), with different step order. Keep one copy and refer to it.
9.  **Z9. "Podaci" appears in two filter groups.** The `build` chip "Podaci i alati" overlaps the kinds "Podaci" and "Alat". Settle the open question before stage 1 ships.
10. **Z10. Scope bundling.** The event conversions, the suggest-script deletion and the `anthropic` pin could go in a separate cleanup commit, so S1.1 stays reviewable.
