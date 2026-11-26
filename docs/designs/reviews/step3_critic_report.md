# Critic Review Report

**Target:** `docs/designs/taxonomy-and-content-refresh.md`, lines 1-423 (everything before "Detailed Implementation Plan")
**Mode:** REVIEW (report only, no fixes applied)

## Reviewer status

| Reviewer | Standard | Status |
| --- | --- | --- |
| `egm:egm-design` | feature-spec-standard | completed |
| `egm:egm-structural` | feature-spec-standard | completed |
| `egm:egm-style` | none | completed (read only the target and CLAUDE.md, so it did not check cross-document claims) |

Totals: 1 Blocker, 14 Major, 13 Nit. Sources: D = design, S = structural, T = style.

## Blocker

### K1. No Risks and Mitigations section (Blocker) [D, S]
- Lines: whole document; nothing between Constraints (75) and Alternatives (308).
- Problem: the standard requires failure modes, security implications, limits and mitigations. The sibling design has such a section. Risks appear only as scattered fragments, and several are unmitigated:
  - Step 3 is blocked on the unmerged `feature/app-notes` branch (61, 78-81).
  - Renaming or merging vocabulary IDs silently breaks shared URLs, because unknown IDs are ignored (224, 306).
  - In stage 2, an LLM opens third-party sites and can edit the repo. That is a prompt-injection and hallucination surface, and the only control is the curator reading the diff (296).
  - There is no dead-link check, although the brief deferred a `status` field on the strength of one. ZG LegalBot (84) was found by hand.
  - The Pagefind API is used in a custom way (233-236).
  - Handling of user-controlled `q` and `tema` query values in `filter.js` is not stated.
  - There is no success check, although the brief had a 3-month one.
- Fix: add a "Risks and Mitigations" H2 before Alternatives, as a table with Risk, Impact and Mitigation columns. Add a short success check.

## Major

### K2. Spec "supersedes" the brainstorm but depends on it; stage 1 prerequisites are missing [D, S] (Major)
- Lines: 6, 21-24, 150, 290-306, 351.
- Problem:
  - The vocabulary values (domains, ways, kinds, regions, the `type`-to-`kind` mapping) live only in the brainstorm. Its own status is "For owner approval", which conflicts with "approved" at line 6.
  - Stage 1 makes `kind` required and removes `type`. The three `type: event` listings (Bajsanje, GONG školica, DEI 2026) have no valid `kind`. Their conversion appears only inside the A6 rejection text.
  - The brainstorm contradicts itself on timing (stage 1 at its line 160, stage 2 at 161-166).
  - ZG LegalBot is referenced by `data/events/zgbit-12.yaml`, so removing it breaks the build. Removing a listing also removes a published `/izvori/<id>/` URL.
- Fix: inline the four vocabulary tables and the type-to-kind mapping, or drop "supersedes" and call the brainstorm a normative companion. Put the event conversions explicitly in stage 1. State the removal procedure for listings that events reference (update the note, and say whether a redirect is needed).

### K3. The "at least 3 listings per value" goal is not shown to be feasible [D] (Major)
- Lines: 53, 150, 181, 306.
- Problem: no per-value counts exist. `information` maps to `reading` but appears only once in the data. `okolis` and `request` are one removal from the threshold. The fallback "merge into nearest neighbour" is meaningless for `region` (what absorbs `eu`?).
- Fix: add a count table from a real first-pass classification. State what happens when a value falls short (exempt kind and region, or merge).

### K4. Listings with no domain vanish when any Tema box is ticked [D] (Major)
- Lines: 152, 227-228.
- Problem: a listing with zero domains can never match "at least one ticked value". The national open data portal is the brainstorm's own example of such a listing.
- Fix: define that a no-domain listing matches every Tema selection, or give it an "all topics" value. Add a CUJ.

### K5. Duplicate labels and inconsistent terminology [D, T] (Major)
- Lines: 14-19, 48, 83, 93, 99, 103, 150, 213-214, 285.
- Problem:
  - "Zajednica" is both the `join` way chip and the `community` kind label.
  - The `build` chip "Podaci i alati" overlaps kinds `data` and `tool`. That weakens the claim of "two independent axes".
  - One concept has several names: domain/topic/Tema, way/verb/path/chip, kind/type/Vrsta, region/place/Mjesto.
  - "Verbs" is wrong, since the chips are nouns.
- Fix: rename one "Zajednica". Treat the `build` overlap as a design issue. Add one table (id, UI label, URL parameter, English prose term) and use only those terms.

### K6. Headline rotation fails on touch and does not meet its accessibility claim [D] (Major)
- Lines: 97-99, 111, 238-245.
- Problem: pause on hover or focus does not work on a phone, and CUJ 2 is a phone journey. A tap can select text that has just changed. Hover and focus pause is not a WCAG 2.2.2 pause control. The reduced-motion text ("Tražim informacije", with or without the "Želim" prefix) is unspecified, and a tap would pick `inform`, which the user never chose.
- Fix: pause on pointerdown, add an explicit pause button, or stop after one cycle. State the exact static text and the tap behaviour.

### K7. Website search approach not weighed; app and site behaviour differ [D] (Major)
- Lines: 233-236, 277, 361-365.
- Problem: the design takes on async Pagefind calls, a 300 ms debounce, per-result fragment fetches, URL-to-ID mapping and stale-response handling, with a silent failure if the import fails or the build used `--no-search`. A simpler option (client-side filtering on title and description, with Pagefind only for notes) is not considered. Line 277 claims the same rules as the site, but Pagefind matches whole-page text and the app matches only title and description.
- Fix: add alternative W5 with a rejection reason. State or align the search difference.

### K8. Goals that cannot be verified or contradict each other [D, T, S] (Major)
- Lines: 54, 56, 160, 181-184, 306.
- Problem:
  - "The build checks this" and "no warnings at the end" conflict with a build that only warns.
  - Nothing warns on a missing `checked`, which is optional.
  - "One style rule" is never defined.
  - "Provjereno" is undefined: it could mean the description, the link or the classification.
- Fix: define the style rule once (for example, timeless, 80-140 characters, no dates or marketing). Either make the length check an error after stage 2 or document per-listing exemptions. Add a warning for a missing `checked`. State what "Provjereno" covers.

### K9. Delivery dependency has no alternative and no mitigation [D] (Major)
- Lines: 79-81.
- Problem: step 3 waits on `feature/app-notes`. The option of building step 3 first and letting step 5 rebase is not weighed, and nothing covers a slip in step 5.
- Fix: add alternative D3 and a mitigation.

### K10. Schema version rejection: wrong rationale and unspecified behaviour [D, S] (Major)
- Lines: 265-268.
- Problem: the stated reason (a cached v2 catalog parsing with empty domains) does not hold, because the cache key changes to `catalog.v3`. The real case is `main` serving a v2 file to a v3 app. The behaviour is not tied to `fetchRemote` (keep cached data) and `loadLocal` (fall back to the bundle) from the earlier design.
- Fix: correct the reason and reference the existing exception and fallback behaviour.

### K11. Filter semantics change is not called out [S, D] (Major)
- Lines: 271-277.
- Problem: the provider ANDs categories with `every`, and `selectPath` clears the selected categories. The spec switches to OR within a group and AND across groups. It does not say whether changing the way clears group filters, or whether "Očisti filtre" resets the way. No alternative or test impact is mentioned.
- Fix: state the interaction rules and note the behaviour change.

### K12. Open Questions: wrong place, non-questions, and a CUJ that depends on an unverified listing [S, D] (Major)
- Lines: 81-85, 93.
- Problem: the section sits before the CUJs, while the sibling puts it after Alternatives. The build chip label is already decided, and the budget and procurement listings are a work item. CUJ 1 promises the procurement portal, which does not yet exist as a listing.
- Fix: move the section after Alternatives and keep only the real open items. Reword CUJ 1 or mark its dependency on the `novac` batch.

### K13. Data-flow diagram is stale and unclear [S] (Major)
- Lines: 126-136.
- Problem: it omits `og_metadata.json` and the screenshots. The branching and the error annotation are ambiguous.
- Fix: add the OG cache input and make the stages explicit, or label it as a delta against the earlier diagram.

### K14. Overview A7 contradicts the filter layout [T] (Major)
- Lines: 214, 285, 355-356.
- Problem: A7 says four filter groups sit behind one button. Only three (Tema, Vrsta, Mjesto) do, and the way chips are a separate row. "Ways in" reuses a defined term as plain English.
- Fix: write "Three filter groups sit behind one button, next to the way chips", and use "entry points".

### K15. Unsupported evidence claims [T] (Major)
- Lines: 31-34, 37.
- Problem: "among the subjects asked for most" and "point the same way" cite no sources or counts.
- Fix: cite them, move them to an appendix, or label them as the curator's judgment.

## Nit

- **K16** [S, T] Lines 279, 285, 388-400: "option A/B/C" is never defined here and collides with the A1-A7 IDs. Rename the layout options (for example L-A) and add one line defining them.
- **K17** [S] Lines 207-288: bold run-in labels ("Home page structure.", "Filter state" and others) act as sub-headings. Promote them to H4.
- **K18** [S, T] Lines 160, 177, 182, 236, 242, 306: "My call" is an informal first-person label, and line 242 gives no reason. Use "Decision:" with a rationale.
- **K19** [S] Lines 380, 400: W3 and L2 rest on "the owner chose". Add a technical reason beside it.
- **K20** [S] Lines 233-236: it never says the earlier "Pagefind is the only JavaScript" rule and the CLAUDE.md note are superseded. List the docs to update.
- **K21** [D] Lines 111, 245: the reduced-motion fallback hardcodes `inform`, against "no taxonomy stays hardcoded". Use the first entry in `ways.yaml` or a `default` flag.
- **K22** [D] Lines 145, 190, 260: `dcat` and the domain `description` are shipped but never displayed. Say where they are used, or defer them.
- **K23** [D] Lines 168-177: validation does not reject duplicate IDs inside one listing's lists or a future `checked` date.
- **K24** [D] Lines 214, 231, 285: the "Filteri (n)" count semantics are undefined (does the way chip count?). The result count and "Nema rezultata" have no `aria-live` or `role=status` requirement.
- **K25** [D] Filtered `/?tema=` URLs: canonical and link-preview behaviour is unstated, although "shareable" is a headline benefit (52).
- **K26** [D] Line 40: "launched with search only" conflicts with "nothing is pushed" (78). Use "built".
- **K27** [T] Wording:
  - Line 4: "EGM draft complete; review pending" is jargon. Use "Draft; awaiting review".
  - Lines 28, 31, 43: replace "carry little signal", "dead end" and "spread it further" with precise phrasing.
  - Line 28: replace "invented... nobody checked" with "generated by an earlier AI session without curator review".
  - Line 42: give the number of affected listings.
  - Lines 72-73: define "near-empty" (below 3 listings) and "motion that gets in the way".
  - Line 182: "a few more characters" is vague.
  - Line 244: the sentence is clumsy, and touch behaviour is unstated.
  - Line 306: define "nearest neighbour".
  - Line 327: the cross-reference to line 71 is misaligned.
  - Lines 333, 399, 355: unverifiable adjectives ("calm", "overload", "common directory layout").
  - Lines 380, 394, 400: "owner" and "curator" should be one term.
- **K28** [S] Line 111 versus 240: it is unclear whether the "Želim" prefix is dropped under reduced motion (overlaps K6; keep as a check once K6 is fixed).
