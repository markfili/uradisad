# Stage 8: Intermediate Zoom Out (full file, after stages 5–7)

*   **Reviewer:** egm-zoom-out (fresh context), with `zoom-out-standard`. It read `zoom_out_report.md`, `comprehension_report.md` and `critic_report.md`.

**Conclusion:** add three small fixes and one short Risks section, and skip the rest of the proposed machinery. Context and root-problem framing still pass.
*   **Priority up:** the fingerprint and hook (Stage 5, Major 3).
*   **Priority down:** the app-migration scope (Stage 5, Major 2), once the owner's "no installs" confirmation is recorded.

## Worth adding

1.  **A short Risks & Mitigations section (Major), at most 4 rows.**
    *   The hook is opt-in and can be bypassed, while Vercel deploys any push.
    *   A bad push breaks both the site and the app feed.
    *   There's no `schemaVersion` bump policy. State it in one line: a breaking change bumps the major.
    *   Pin Pagefind.
    *   The Hobby limits are already covered (L228).
2.  **Resolve B1 (Major).** Record the owner's confirmation and its basis in one sentence at L350. Do **not** re-add the legacy files, which Alternative F rejected.
3.  **Fingerprint fix (Major).** One input list that includes the screenshots, fonts, icon and `vercel.json`, cut to what `site/` actually depends on. If it can't stay short and accurate, drop the hook and rely on the Verification Plan.
4.  **Description audit (Minor scope, Major value).** A one-time step in item 1: print an old-versus-new text diff for the 31 non-editorial listings and have the curator skim it. No tooling. Soften "no visible change" (L52).

## Over-complication: do not add

*   **A check against previously published IDs** (Critic M3). One line is enough: IDs are written by hand at migration and reviewed in the diff, and duplicates are rejected.
*   **Legacy three-file output.**
*   **Extra validation rules.** At most duplicate `url`, because the caches are keyed by URL.
*   **A field table for listings** (Comprehension 6). Point to `data/sources.yaml` instead.

## Other

*   **Committed Pagefind output (Critic M4), Major.** Either gitignore `site/pagefind/` and run Pagefind on Vercel, or accept the repo growth explicitly. The reviewer leans toward accepting it and noting it.
*   **Nit cleanups still open:**
    *   the undefined "decision 1/3" references;
    *   "steps 1–2a" vs "first three steps";
    *   the stale `assets/categories.json` path (L160, L217);
    *   the L35 changelog note;
    *   "latest 2–3" vs "latest 3".
*   **App-scope YAGNI (L186, L592).**
    *   `UnsupportedSchemaException` is an acceptable cost of having `schemaVersion`.
    *   The real cuts are `seenAt` in the app and `series.yaml` for a single series.
