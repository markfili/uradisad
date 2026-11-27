# Investigator: aktivizam

Owner (approves instruction changes): Marko

## Hard rules
- Never push `feature/static-site` or deploy to Vercel until roadmap steps 3–6 are done (owner, 2026-11-26; see memory `project-roadmap-no-push-until-done`).
- Allowed checks: `flutter analyze`, `flutter test`, `scripts/.venv/bin/pytest`, `scripts/build.py --check`.

## Paths
- Spec / source of truth: `docs/designs/data-contract-and-static-site.md`; roadmap: `docs/designs/reviews/concepts_brief.md`.

## Active lessons

- [seen 1] The design doc's Verification Plan (`docs/designs/data-contract-and-static-site.md:427`: Vercel preview from a pushed branch) and Goal (`:49`: the note is live at a public URL) make "push" look like the finish line for steps 1–2a. Workers keep suggesting it unless the no-push memory is loaded. Check that a worker on this branch saw the memory. — 2026-11-26 (uradi-sad): after "commit, no push yet" (12:14) it suggested pushing at 12:16, 12:18 and 12:19.
- [seen 1] Flutter is pinned with fvm (`.fvmrc`, 3.50.1; SDKs in `~/Development/flutter/fvm/versions`). A plain `flutter upgrade` changes the shared SDK folder in place. Check that folder with `git -C <sdk> describe --tags` and `git status -s`. — 2026-11-26 (uradi-sad): `flutter upgrade` at 19:23 changed 3.47.5; restored at 19:41, all SDKs clean afterwards.
- [seen 1] Content-batch subagents claim "dead site" or "not referenced" without checking. Verify with `curl -sI <url>` and `grep -rn <id> data/`. — 2026-11-26 (uradi-sad): LegalBot was called dead (it was a URL typo) and "unreferenced", but `data/events/zgbit-12.yaml:15` references it.
- [seen 2] The owner nudges ("go on!", "is the worker done?") when the agent ends a turn while background work runs without saying so. Check the last assistant text before each nudge. — 2026-11-26: 17:02 "S1.2 … is in progress", then "go on!" at 17:10; "is the worker done?" at 16:15.

## Declined
