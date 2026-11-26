# Re-review (Stages 7 and 9), 2026-11-26

This was the one allowed re-audit, run after C1–C16 were applied. Six reviewers ran in two batches of three: design, structure, style, implementation readiness, and codebase details (two of them for Stage 9). Every reviewer started from a fresh context.

**Verdict: ready to implement.** All earlier Blockers and Majors are resolved. M3 (ID enforcement) is only partly resolved, and that is accepted: one curator, and no published IDs yet.

The re-review raised new items, and all of them are applied in the design:

- Stale item references (items 14/15, item 26, item 1) are corrected.
- A "Terms" paragraph is added: curator = owner, and listing = source = `/izvori/`.
- Pagefind index determinism is stated as an assumption, and the "build twice" step checks it.
- A fresh-clone check is added for the hook.
- `build.py` runs its subprocesses from the repo root.
- `blurb` is required.
- The series and date line format is specified.
- Events with the same date are ordered by `id`.
- The audit is printed with a one-off command.
- Item 23 lands with Group 3. It now also covers `seed_paths.py` and `generate_feature_graphic.py` (stale `merge_sources.sh` message, old venv).

Left as nits, not applied: uneven horizontal rules, and thresholds for "traffic grows" and "becomes heavy".
