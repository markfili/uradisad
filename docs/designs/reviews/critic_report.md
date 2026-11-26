# Stage 7: Critic Review (FeatureRange, lines 1–355)

*   **Reviewers (fresh context):** egm-design (`feature-spec-standard`), egm-structural (`feature-spec-standard`), egm-style
*   **Goldfish context:** `CLAUDE.md`, `lib/widgets/source_card.dart`

**Verdict:** revise before approval. There is 1 Blocker (raised by design), and the feature-spec standard's required Risks & Mitigations section is missing (raised by both design and structure). The alternatives section was rated strong by both reviewers.

## Blocker

*   **B1 (design, L350): the "no active app installs" premise is unsupported in the document.**
    *   The repo history points the other way: version code 3 was "already used on Play", and in-app updates are implemented.
    *   Installed builds fetch `manifest.json`, `categories.json` and `sources.json` from GitHub raw (`lib/data/activism_api.dart:11-19`). L188 deletes all three, so those builds would silently stop updating.

    *Fix:* verify the install base. Either keep the legacy files for one release cycle, or state explicitly that the freeze is accepted and why.

## Major

*   **M1 (design + structure): no Risks & Mitigations section.** Risks that should be in it:
    *   the pre-push hook is opt-in per clone and bypassed by `--no-verify`, while Vercel deploys on any push;
    *   a bad push to `main` breaks both the app feed and the site;
    *   GitHub raw caching;
    *   no `schemaVersion` bump policy;
    *   the Pagefind/`npx` pin;
    *   Vercel Hobby limits.

    *Fix:* add a risk / impact / mitigation table after the Technical Plan.
*   **M2 (design, L167 vs L52): "curated always wins" changes visible text.** 31 listings currently show OG text, and their curated text may be empty or stale. *Fix:* add a migration audit (a per-listing diff of old and new descriptions) and soften "no visible change".
*   **M3 (design, L146–148): no migration plan for the IDs of the 44 existing listings.** Nothing says who writes them, how collisions are handled, or how "IDs never change" is enforced. *Fix:* define the process and an enforcement mechanism (e.g. a check against the previously published IDs).
*   **M4 (design, L134, L211, L326): committed Pagefind output.** The "git stores identical files once" argument doesn't apply to `site/pagefind/`, whose index chunks change on every build and grow the repo. *Fix:* justify it, or exclude it and generate it elsewhere.
*   **M5 (design + structure, L217): fingerprint gaps.** The input list misses:
    *   `build.py` itself, `SITE_URL`, the dependency versions and `vercel.json`;
    *   the screenshots, fonts and icon.

    `--check` also needs the venv, which a fresh clone lacks. *Fix:* one complete input list.
*   **M6 (structure, L11 vs L29): the Overview still says Flutter web "isn't hosted anywhere".** *Fix:* correct it, and fold the "Correction" note (L35) into the text.
*   **M7 (structure, L45): the Goals promise "the existing filters" on the catalog page**, while the Resolved list and the page table say search only. *Fix:* "search only".
*   **M8 (structure + style, L1/L13/L19/L56): the step numbering is inconsistent.** The title says "steps 1–2a", while the Overview says "first three steps" and lists 3 items. *Fix:* one numbering scheme that matches the brief.
*   **M9 (style, L68): hedged, circular sentence about settling the name first.** The design reviewer also asks for a firmer recommendation, since shared previews on the old domain will disagree with a later canonical URL. *Fix:* "Settle the name before sharing the ZGBit #12 link."
*   **M10 (style, L330): "(as far as known)" is an unverifiable claim.** *Fix:* cite a source or delete it.

## Nit

*   **"Decision 1/3" references (L196, L247, L544) are undefined** (structure, style). Name the Resolved bullets instead.
*   **Open Questions sits before the CUJs**, and "Resolved during drafting" should be an H3 (structure).
*   **Inconsistent indentation:** L205–206 use 2 spaces where the document uses 4 (structure).
*   **Repetition and edit history:** L28–29 say the same thing twice, and the L35 Correction note is a draft artifact (all three reviewers).
*   **Mislabelled Non-Goal:** "No automatic tagging" doesn't match its content (structure).
*   **Uneven horizontal rules** between H2 sections (structure).
*   **Wording:**
    *   "then" at L207 is redundant;
    *   "the standard parts of a web page" at L50 is vague;
    *   L152 repeats Alternative J;
    *   "a real obstacle" at L262 is subjective;
    *   "costs nothing" at L326 is hyperbole.

    (style)
*   **`og:image`:** the size and dimensions are unspecified (screenshots may exceed messenger limits), and the default image isn't in the asset list (design).
*   **Missing validation rules:** duplicate listing `url`, unknown `paths` values, and the same listing twice in one event (design).
*   **`cleanUrls` + `trailingSlash` + redirect behaviour** is asserted, not verified (design).
*   **The `schemaVersion` bump policy is undefined** (design).

## Author's note on B1 (for the resolution step)

During drafting, the owner stated there are no active installs and no public Play listing. The reviewers didn't have that statement. Resolution therefore means recording the owner's confirmation and its basis in the document (Play Console: no published release; internal-track installs, if any, belong to the owner), not re-architecting.
