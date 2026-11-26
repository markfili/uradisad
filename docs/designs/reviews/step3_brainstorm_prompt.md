Brainstorm step 3 of the HR AKTIVIZAM roadmap: the taxonomy redo and the content refresh, done together. Repo: this one, branch feature/static-site.

## Where things stand
Steps 1, 2 and 2a are done and committed (not pushed). The design is in docs/designs/data-contract-and-static-site.md.
- **Data:** data/sources.yaml has 47 listings with slug IDs. There are also data/series.yaml, data/events/<id>.yaml (ZGBit #12 is the pilot note) and data/categories.json.
- **Build:** scripts/build.py validates the data and writes assets/catalog.json (schemaVersion 2) and the static site in site/ (Jinja2, Pico CSS, Pagefind).
- **Website:** search only, no filters, until this step.
- **Android app:** reads catalog.json and keeps today's category and path filters. The paths are hardcoded in lib/data/activism_path.dart.
- Nothing is pushed until steps 3–6 are all done.

## Already decided (docs/designs/reviews/concepts_brief.md, "Key Decisions")
- **Two independent axes:**
  - data domains, for civic hackers (the main audience);
  - ways to act, for citizens (the second audience).
- **Data domains:**
  - about 8, with Croatian names;
  - each mapped to an EU DCAT-AP theme, but the 13 themes are not adopted directly;
  - at most 2 per listing;
  - organisations and communities get a "topic of work" from the same list;
  - the current paths okolis, grad and digitalno are topics, so they become domains.
- **Ways to act:**
  - 6 proposed IDs, inform, watch, request, join, learn and build, each with three voices (imperative, first person, noun chip label);
  - at most 2 per listing;
  - stored as data, not code;
  - "Pratim vlast" is renamed;
  - the table of proposed wording is in the brief.
- **"Želim …" headline:** rotates above the catalog through the first-person voices. Tapping it selects that filter. It stays static under reduced motion. Chip labels never rotate.
- **`kind` replaces `type`:** data, tool, organisation, community, event, reading.
- **Style rule for descriptions:** one sentence, 80–140 characters, present tense, what it is plus what you can do with it, no superlatives or years. The curated text always wins over OG text; the build already enforces that.
- **Rejected already:**
  - tags or `uses` as a third filter row;
  - one prefixed tag space;
  - deriving paths from domains;
  - adopting the DCAT-AP themes directly;
  - an automatic tagging pipeline.

## Please explore
1. **Data domains.** Propose the final list of about 8, in Croatian with English IDs and the DCAT-AP mapping. Test it against all 47 listings: how many land in each domain, and which listings don't fit?
2. **Ways to act.** Check the 6 IDs and their three voices against the listings. Is each one used by at least 3 listings? Are any two hard to tell apart (e.g. watch vs request)?
3. **`kind`.** Map today's `type` values onto `kind`. Decide whether an event-type listing (Bajsanje, DEI 2026, GONG školica) should stay a listing or become a note.
4. **Migration.** The 25 old categories become domains plus ways to act. Write the mapping table and say what happens to the 11 categories used only once. Cover the app and the site together:
   - `data/` changes;
   - validation;
   - the catalog.json schemaVersion (does it go to 3?);
   - removing the hardcoded Dart paths;
   - the Flutter filter UI;
   - the website filters (Pagefind filters or static per-filter pages).
5. **Filters UI.** How do domains and ways to act sit together, on mobile and desktop, in the app and on the website, without overload? Where does the rotating headline go?
6. **Content refresh workflow.** How should all 47 descriptions and their classifications be redone with an LLM-assisted session and curator review, in reviewable batches? Should a `checked` date be added per listing?
7. **Scope check.** Is it enough to do the taxonomy and the content together in one design, or should they be split?

I want options with trade-offs, a recommendation, and the open questions I need to decide, not code. Use subagents to brainstorm and explore.
