// Home page filters: way badges, topic checkboxes, search and the "Želim ..." board.
// State lives in the URL query: zelim, tema, vrsta, mjesto (comma-separated), q.
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const filters = $("#filters");
const panel = $("#filter-panel");
const layout = $("#catalog-layout");
const q = $("#q");
const cards = $$("#catalog-main .card[data-id]");
const GROUPS = ["tema", "vrsta", "mjesto"];
const ATTR = { tema: "domains", vrsta: "kind", mjesto: "region" }; // card data-* names
const radios = $$("input[name=zelim]");
const boxes = Object.fromEntries(GROUPS.map((g) => [g, $$(`input[name=${g}]`)]));
let hits = null; // null = no search; otherwise a Set of listing IDs
let searchSeq = 0;
let pagefind = null;

// ---------- state <-> controls <-> URL ----------
// Values are only compared with the controls' own IDs, never inserted as HTML.
function readUrl() {
  const p = new URLSearchParams(location.search);
  const way = p.get("zelim") || "";
  const known = radios.find((r) => r.value === way);
  (known || radios[0]).checked = true;
  for (const g of GROUPS) {
    const want = new Set((p.get(g) || "").split(",").filter(Boolean));
    for (const b of boxes[g]) b.checked = want.has(b.value);
  }
  q.value = p.get("q") || "";
  // Fold-outs that hold a filter from the URL start open.
  for (const d of $$("#filter-panel details")) if ($$("input:checked", d).length) d.open = true;
}

function state() {
  const s = { zelim: radios.find((r) => r.checked)?.value || "" };
  for (const g of GROUPS) s[g] = boxes[g].filter((b) => b.checked).map((b) => b.value);
  s.q = q.disabled ? "" : q.value.trim();
  return s;
}

function writeUrl(s) {
  const p = new URLSearchParams();
  if (s.zelim) p.set("zelim", s.zelim);
  for (const g of GROUPS) if (s[g].length) p.set(g, s[g].join(","));
  if (s.q) p.set("q", s.q);
  const qs = p.toString().replace(/%2C/g, ",");
  history.replaceState(null, "", location.pathname + (qs ? "?" + qs : ""));
}

function apply() {
  const s = state();
  let shown = 0;
  for (const c of cards) {
    let ok = !s.zelim || c.dataset.ways.split(" ").includes(s.zelim);
    for (const g of GROUPS) {
      if (!ok || !s[g].length) continue;
      const have = c.dataset[ATTR[g]].split(" ");
      ok = s[g].some((v) => have.includes(v));
    }
    if (ok && hits) ok = hits.has(c.dataset.id);
    c.hidden = !ok;
    if (ok) shown++;
  }
  $("#result-count").textContent = `Prikazano ${shown} od ${cards.length}`;
  $("#no-results").hidden = shown > 0;
  $("#no-results-hint").textContent = s.q
    ? `Nijedan zapis ne odgovara izrazu „${s.q}”. Probaj kraći izraz ili makni neki filtar.`
    : "Makni neki filtar da vidiš više.";
  const n = GROUPS.reduce((a, g) => a + s[g].length, 0);
  $("#filter-count").textContent = n ? String(n) : "";
  writeUrl(s);
  headline.sync(s.zelim);
}

// ---------- search (Pagefind JavaScript API) ----------
function noSearch() {
  q.disabled = true;
  q.value = "";
  q.placeholder = "Pretraga trenutno nije dostupna";
  $("#search-status").textContent = "Pretraga trenutno nije dostupna";
  hits = null;
}

function listHits(notes) {
  const ul = $("#note-hits");
  ul.replaceChildren(...notes.slice(0, 5).map((n) => {
    const a = document.createElement("a");
    a.href = n.url;
    a.textContent = n.title;
    const li = document.createElement("li");
    li.append(a);
    return li;
  }));
  $("#note-hits-box").hidden = ul.children.length === 0;
}

async function search() {
  const text = q.value.trim();
  const seq = ++searchSeq;
  if (!text) { hits = null; listHits([]); apply(); return; }
  if (!pagefind) return; // startup runs the search once Pagefind has loaded
  try {
    const res = await pagefind.search(text);
    const data = [];
    const first = res.results.slice(0, 100);
    // In small batches: the local `build.py --serve` server drops many parallel requests.
    for (let i = 0; i < first.length; i += 4) {
      data.push(...await Promise.all(first.slice(i, i + 4).map((r) => r.data())));
    }
    if (seq !== searchSeq) return;
    const ids = new Set();
    const notes = [];
    for (const d of data) {
      const path = d.url.replace(/[#?].*$/, "").replace(/index\.html$/, "");
      const m = path.match(/^\/izvori\/([a-z0-9-]+)\/?$/);
      if (m) ids.add(m[1]);
      else if (path.startsWith("/biljeske/") && path.split("/").filter(Boolean).length > 1) {
        notes.push({ url: path, title: d.meta?.title || path });
      }
    }
    hits = ids;
    listHits(notes);
  } catch (e) {
    if (seq !== searchSeq) return;
    noSearch();
    listHits([]);
  }
  apply();
}

let timer;
q.addEventListener("input", () => {
  clearTimeout(timer);
  if (!q.value.trim()) { search(); return; }
  timer = setTimeout(search, 300);
});

// ---------- board ----------
// The destination cycles through the ways until one is picked, then holds on it.
// The line square takes the colour and pictogram from that way's badge.
const headline = (() => {
  const dest = $("#want");
  const line = $("#board-line");
  const board = line.closest(".board");
  const voices = JSON.parse(dest.dataset.voices);
  const mq = matchMedia("(prefers-reduced-motion: reduce)");
  let idx = 0, tick = null, selected = "", hover = false;
  const h1 = dest.closest("h1");

  // Reserve the height of the longest destination so the page below does not jump.
  const reserve = () => {
    h1.style.minHeight = "";
    const keep = dest.textContent;
    let max = 0;
    for (const v of voices) {
      dest.textContent = v.headline;
      max = Math.max(max, h1.offsetHeight);
    }
    dest.textContent = keep;
    h1.style.minHeight = max + "px";
  };

  const render = () => {
    const v = voices[idx];
    dest.textContent = v.headline;
    const sq = $(`label[for="zelim-${v.id}"] .sq`);
    if (sq) {
      line.style.background = sq.style.background;
      line.replaceChildren(...[...sq.childNodes].map((n) => n.cloneNode(true)));
    }
  };
  const schedule = () => {
    clearTimeout(tick);
    if (mq.matches || selected || hover) return;
    tick = setTimeout(() => { idx = (idx + 1) % voices.length; render(); schedule(); }, 3000);
  };

  board.addEventListener("pointerenter", (e) => { if (e.pointerType === "mouse") { hover = true; schedule(); } });
  board.addEventListener("pointerleave", () => { hover = false; schedule(); });
  mq.addEventListener("change", () => { if (mq.matches && !selected) { idx = 0; render(); } schedule(); });
  let resizeTimer = null;
  addEventListener("resize", () => {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(reserve, 150);
  });

  return {
    reserve,
    sync(way) {
      const was = selected;
      selected = way;
      if (way) idx = Math.max(0, voices.findIndex((v) => v.id === way));
      else if (was) idx = 0;
      render();
      schedule();
    },
  };
})();

// ---------- controls ----------
// After a user pick of a way, bring the results into view (never on load or URL restore).
function toResults() {
  const main = $("#catalog-main");
  const top = main.getBoundingClientRect().top;
  if (top > 0 && top < innerHeight * 0.5) return;
  main.scrollIntoView({
    behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth",
    block: "start",
  });
}
filters.addEventListener("change", (e) => {
  apply();
  if (e.target.name === "zelim") toResults();
});
panel.addEventListener("change", apply);
$("#filter-toggle").addEventListener("click", (e) => {
  const open = e.currentTarget.getAttribute("aria-expanded") !== "true";
  e.currentTarget.setAttribute("aria-expanded", String(open));
  panel.hidden = !open;
});
$("#clear").addEventListener("click", () => {
  radios[0].checked = true;
  for (const g of GROUPS) for (const b of boxes[g]) b.checked = false;
  q.value = "";
  search();
});

// ---------- startup ----------
filters.hidden = false;
layout.classList.add("js");
document.documentElement.classList.add("js-on");
headline.reserve();
readUrl();
apply();
import("/pagefind/pagefind.js")
  .then(async (pf) => { await pf.init(); pagefind = pf; if (q.value.trim()) await search(); })
  .catch(() => { noSearch(); apply(); });
