---
name: Uradi sad
description: Signalizacija. A civic catalog laid out like public wayfinding, where every way to act is a coloured line.
colors:
  signal-white: "#FFFFFF"
  ink: "#000000"
  ink-soft: "#222222"
  grey-text: "#4A4A4A"
  rule: "#D6D6D6"
  line-inform: "#1E50A0"
  line-watch: "#FFC20E"
  line-request: "#D52B1E"
  line-join: "#00843D"
  line-learn: "#E87722"
  line-build: "#6A3D9A"
  dark-page: "#000000"
  dark-text: "#FFFFFF"
  dark-grey-text: "#B5B5B5"
  dark-rule: "#3A3A3A"
  brand: "#1E50A0"
typography:
  board-destination:
    fontFamily: "Big Shoulders, sans-serif"
    fontSize: "clamp(2.5rem, 7vw, 5.75rem)"
    fontWeight: 800
    lineHeight: 0.95
    letterSpacing: "-0.005em"
  board-lead:
    fontFamily: "Big Shoulders, sans-serif"
    fontSize: "clamp(1.25rem, 2.4vw, 1.75rem)"
    fontWeight: 600
    lineHeight: 1
  page-title:
    fontFamily: "Big Shoulders, sans-serif"
    fontSize: "clamp(3rem, 9vw, 5.5rem)"
    fontWeight: 800
    lineHeight: 0.95
  stop-title:
    fontFamily: "Big Shoulders, sans-serif"
    fontSize: "1.6rem"
    fontWeight: 800
    lineHeight: 1.05
  section-title:
    fontFamily: "Big Shoulders, sans-serif"
    fontSize: "1.35rem"
    fontWeight: 800
    lineHeight: 1
  body:
    fontFamily: "Atkinson Hyperlegible Next, system-ui, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.55
  lede:
    fontFamily: "Atkinson Hyperlegible Next, system-ui, sans-serif"
    fontSize: "1.25rem"
    fontWeight: 400
    lineHeight: 1.55
  label:
    fontFamily: "Atkinson Hyperlegible Next, system-ui, sans-serif"
    fontSize: "1rem"
    fontWeight: 600
    lineHeight: 1.2
rounded:
  none: "0px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "24px"
  xl: "32px"
  xxl: "48px"
components:
  board:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.signal-white}"
    rounded: "{rounded.none}"
    padding: "36px 40px"
  board-dark:
    backgroundColor: "{colors.signal-white}"
    textColor: "{colors.ink}"
  line-badge:
    backgroundColor: "{colors.signal-white}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.none}"
    height: "48px"
  line-square:
    size: "44px"
    rounded: "{rounded.none}"
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.signal-white}"
    typography: "{typography.label}"
    rounded: "{rounded.none}"
    height: "52px"
    padding: "0 24px"
  button-primary-hover:
    backgroundColor: "{colors.line-inform}"
  button-secondary:
    backgroundColor: "{colors.signal-white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.none}"
    height: "48px"
  input-search:
    backgroundColor: "{colors.signal-white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.none}"
    height: "48px"
  listing-row:
    textColor: "{colors.ink}"
    padding: "18px 0"
---

# Design System: Uradi sad

## Overview

**Creative North Star: "Signalizacija"**

The site reads like public wayfinding in Zagreb: tram line boards, railway departure boards, and the Zagreb school of graphic design (EXAT 51, Picelj, Bućan). The six ways a citizen can act are **lines**. Each line has one colour and one pictogram, and every listing shows the lines that stop at it. The metaphor is the filter model, so being bold and being easy to find point the same way.

Boldness goes into one place, the **departure board**: a full-width ink panel at the top of the home page that reads "Želim / pratiti odluke i novac". Everything under it is quiet and dense. The catalog is a list of stops separated by rules, not a grid of cards, and type carries the hierarchy. The look is flat, square and high-contrast, like signage. The references are civic design and public signage, never state symbols or nostalgia.

The design is tested in `docs/designs/site-redesign-brief.md` (direction B). The mocks compared there were B against A, Plakat.

**Key characteristics:**
- White and ink, plus six line colours that mean a way, and nothing else.
- One signage grotesk for display, one hyperlegible sans for reading.
- Square corners everywhere, with rules instead of boxes.
- Sentence case on every sign.
- Every core effect ports to Flutter: flat colour, type, borders, a greyscale filter.

## Colors

Signal white and ink carry the page. The six line colours are information, not decoration.

### Line colours (one per way, from `data/ways.yaml`)
- **Line blue** (#1E50A0), **Saznaj** (`inform`): white pictogram.
- **Signal yellow** (#FFC20E), **Prati odluke i novac** (`watch`): **ink** pictogram, because white on yellow fails contrast.
- **Line red** (#D52B1E), **Zatraži i prijavi** (`request`): white pictogram.
- **Line green** (#00843D), **Uključi se** (`join`): white pictogram.
- **Line orange** (#E87722), **Nauči** (`learn`): **ink** pictogram, because white is 2.9:1.
- **Line violet** (#6A3D9A), **Izgradi nešto** (`build`): white pictogram.

### Neutral
- **Signal white** (#FFFFFF): page and badge ground in light mode, and the board in dark mode.
- **Ink** (#000000): text, the board, primary buttons, the top rule of the list, and the dark-mode page. Pure black, never a tinted near-black.
- **Ink soft** (#222222): listing descriptions.
- **Grey text** (#4A4A4A, 8.9:1 on white): secondary meta such as region and counts.
- **Rule** (#D6D6D6): rules between stops, and the outline of unselected badges.
- **Dark mode:** the page is ink, text is white, secondary text is #B5B5B5 and rules are #3A3A3A. The board **inverts to white** with ink text, and the line colours stay the same.

### Brand slot
- **brand** is an alias. It points at Line blue today, and only the wordmark, `theme-color` and the app icon use it. When the naming session settles, remap it here. Components never read `brand` directly.

### Named rules
**The Colour Is Information Rule.** A line colour means one way, everywhere: web, app, OG images. Nothing else uses those six colours: no buttons, links, highlights or illustrations.

**The Never Alone Rule.** A line colour always comes with its pictogram, and with its name wherever there's room. Colour alone never identifies a way, so six colours stay usable for colour-blind readers.

## Typography

**Display font:** Big Shoulders (OFL, variable weight 100–900), with a sans-serif fallback.
**Body font:** Atkinson Hyperlegible Next (OFL, variable weight 200–800), with system-ui as fallback.

**Character:** a condensed signage grotesk for anything that works as a sign (the board, titles, section heads), and a sans designed for legibility for everything read. Both cover Č Ć Đ Š Ž and their lowercase forms. This was checked on 2026-11-28.

### Hierarchy
- **Board destination** (800, clamp 2.5–5.75rem, 0.95): the way in "Želim …"; only on the board.
- **Board lead** (600, clamp 1.25–1.75rem): "Želim", in #CFCFCF on the ink board.
- **Page title** (800, clamp 3–5.5rem, 0.95): the h1 on listing, note and about pages.
- **Stop title** (800, 1.6rem, phone 1.4rem): a listing's name in the catalog.
- **Section title** (800, 1.35rem): facet legends and section headings.
- **Lede** (400, 1.25rem, 1.55): the first paragraph on Read pages.
- **Body** (400, 1.0625rem, 1.55): at most 65ch.
- **Label** (600, 1rem): badges, buttons, navigation.

### Named rules
**The Sentence Case Sign Rule.** Real signage often uses all caps; these signs don't. No tracked uppercase labels, no eyebrows above headings and no monospace.

## Layout

- **Container:** padding of clamp(1rem, 4vw, 3rem) on each side. Content is left-aligned throughout.
- **Home (Operate):** header, the board, the line badges (wrapped on desktop; one scrolling row on phones), search with the Filteri button, then the catalog. From 1024 px the facets become a 14rem sidebar beside the catalog.
- **Catalog row (stop):** a 7.5rem greyscale thumbnail, then the badges, title and description, then a 9rem right-aligned column with the kind (bold) over the region. On phones, a 5.5rem thumbnail, and the kind and region join into one line under the description.
- **Read pages:** one column of at most 44rem. Listing pages put the line badges at the top like a station sign, then the title, lede, "Otvori stranicu", the facts list (Tema, Vrsta, Mjesto, Provjereno), "Viđeno na", and a smaller screenshot last.
- **Spacing:** 4, 8, 16, 24, 32 and 48 px. There's more space above a heading than below it.
- **Without JavaScript:** no board animation and no filter controls. The board shows a static "Želim …" with the first way, and the full list renders, so the page still looks finished.

## Elevation & Depth

None. The system is flat: no shadows, no blur, no layered surfaces. Depth comes from the ink board and from 2 px ink rules. The only shadow-like effect is the focus ring's yellow halo (`box-shadow: 0 0 0 6px #FFC20E` outside a 3 px ink outline).

## Shapes

Every corner is square (0 px), including inputs and buttons (overriding Pico's `--pico-border-radius`). Borders are 2 px ink for anything you act on and 1 px rule colour between stops. The one recurring shape is the **line square**: a solid square of a line colour holding a pictogram, at 44, 22 or 6.5rem.

## Components

### Line badge (signature)
- A 48 px tall row: a 44 px line square with its pictogram, then the way's name as a label, then 16 px of padding. Unselected, it has a 2 px rule border. Selected, it has a 2 px ink border plus a 1 px inset (3 px in total).
- "Sve" is a badge with no square.
- Each badge is a radio input with its label, and keeps the `zelim` URL parameter.
- In a catalog row it's a mini badge: a 22 px square with the pictogram and no name. The group carries `role="img"` with the way names as its label.

### Board (signature)
- A full-width ink panel: a line square on the left (clamp 3.5–6.5rem, the active way's colour and pictogram) and the h1 on the right with "Želim" over the destination.
- **Motion:** the destination cycles through the six ways until the user picks one, then holds on the picked way. Picking also recolours the line square. With `prefers-reduced-motion`, there's no cycling, only a static first way. This is the page's one moment of motion.
- **Dark mode:** a white panel with ink text.

### Pictograms
- Six icons on one 24 px grid, with a 2 px stroke and round caps and joins, kept in one place (`scripts/static/` for the web, and the same paths for Flutter).
- inform is an eye; watch is a magnifier with a coin; request is a document with an arrow; join is two people; learn is an open book; build is a wrench.

### Buttons
- **Primary:** ink fill with white label, 52 px tall, square. On hover the fill turns Line blue (a hover state, not a way). Used for "Otvori stranicu".
- **Secondary:** white with a 2 px ink border, 48 px. Used for "Filteri", which shows its count in a small ink square.
- External links end with an arrow icon plus a visually hidden "(vanjska stranica)", never a ↗ character.

### Inputs / fields
- **Search:** 48 px tall, 2 px ink border, square, with placeholder text in #5A5A5A.
- **Checkboxes:** at least 36 px tall rows, using `accent-color: ink`.
- **Focus:** a 3 px ink outline with 3 px offset, plus a 6 px yellow halo, on every control.

### Navigation
- The wordmark sits left in Big Shoulders 800. The links sit right in label type, and the current page gets a 3 px ink underline bar.
- Below 700 px, an "Izbornik" button (48 px, 2 px border) opens the menu.

### Listing row (stop)
- Rules between rows (1 px rule colour) and a 2 px ink rule above the list.
- The thumbnail is greyscale and shows colour on hover. Thumbnails are resized to the card width and served in a modern format with `srcset`.

## Do's and Don'ts

### Do:
- **Do** take way colours and pictograms from `data/ways.yaml` (`color`, `icon`), so the app never hard-codes them.
- **Do** keep text contrast at WCAG AA in both modes: ink text on yellow and orange, and white on blue, red, green and violet.
- **Do** match Pico's selectors when overriding its variables, for example `:root:not([data-theme=dark])` and the dark-scheme pair.
- **Do** keep every touch target at least 44 px tall (48 dp in the app).

### Don't:
- **Don't** use a line colour for anything except its way.
- **Don't** lay the catalog out as a card grid, or add soft shadows, rounded corners or gradients.
- **Don't** add numbered markers: the ways are not a sequence.
- **Don't** use state or party symbols (red star, šahovnica, raised fists) or a "Yugo-nostalgia" pastiche.
- **Don't** join meta with middle dots. The kind and region go in their own column.
- **Don't** animate anything other than the board.
