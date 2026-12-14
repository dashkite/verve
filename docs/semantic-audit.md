# Verve Semantic HTML5 Coverage Audit

This document records the structured element-and-pattern coverage audit of
`@dashkite/verve` against four complementary open reference designs:
[Pico CSS](https://picocss.com/), [Missing.css](https://missing.style/),
[Open Props Normalize](https://open-props.style/), and
[Every Layout](https://every-layout.dev/).

## Audit Scope and Exclusions (`HL3-CORE` Purity)

`@dashkite/verve` provides a universal, scope-pure HTML5 and Shadow DOM `:host`
stylesheet baseline organized into five explicit cascade layers:

```css
@layer reset, lexicon, semantic, forms, utilities;
```

The following application-specific or platform-specific conventions are
intentionally excluded from `@dashkite/verve` and remain in `@dashkite/arbor`
or `@dashkite/posh`:

- SPA page/view visibility rules (`.page:has(.view:not(.active))`,
  `.view:not(.active)`)
- Unused heading-level shadow parts (`::part(L2)`..`::part(L4)`)
- Kite prompt chrome (`.prompt > footer nav`) and social icon rules (`.socials`,
  `svg.svg-inline--fa`)
- Application-specific selectors (`.logo`, `.tag`, `.badge`, `.error-banner`,
  `[data-archetype]`, `[data-section]`, `[data-affordance]`)

## Reference Cross-Audit Matrix

| Category | Element / Pattern | Pico CSS | Missing.css | Open Props Normalize | Every Layout | Prior Verve Status | Target Layer & Implementation |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Document & Reset | `*, *::before, *::after` `box-sizing: border-box` | Yes | Yes | Yes | Yes | Present | `@layer reset`: preserve `box-sizing: border-box`, reset margins, restore `dialog` `margin: auto` |
| Document & Reset | `html` (`color-scheme`, text-size-adjust, `interpolate-size`) | `color-scheme: light dark` | Yes | `color-scheme: light dark` | — | Broken (`height: 100%`, no `color-scheme`) | `@layer reset` + `@layer lexicon`: `color-scheme: light dark`, `-webkit-text-size-adjust: 100%`, `interpolate-size: allow-keywords` |
| Document & Reset | `body` (`min-height: 100dvh`, antialiased, font, fg/bg) | Yes | Yes | Yes | — | Broken (commented colors, undefined `--base-font`) | `@layer reset` (`min-height: 100dvh`, `-webkit-font-smoothing: antialiased`) + `@layer semantic` (`--foreground`, `--background`, `--copy-font`) |
| Document & Reset | `img, picture, video, canvas, svg, iframe` | Responsive block | Responsive | `display: block; max-inline-size: 100%` | Frame / Cover | Partial (missing `picture { display: contents }`, `iframe`, `height: auto`) | `@layer reset`: responsive block media, `height: auto`, `picture { display: contents }` |
| Document & Reset | `:focus-visible` ring | `--outline-width` | Yes | `outline-offset` | — | Broken (`.button` only) | `@layer semantic`: `:focus-visible { outline: 2px solid var(--highlight); outline-offset: 2px; }` |
| Document & Reset | `@media (prefers-reduced-motion: reduce)` | Yes | — | Yes | — | Missing | `@layer reset`: neutralize animation/transition durations and smooth scrolling |
| Color System & Modes | 3-tier surfaces (`.primary`, `.secondary`, `.tertiary`) | Theme surfaces | `--bg`/`--fg` + callouts | `--surface-1..4`, `--text-1..2` | Invert / Theme | Broken (`lexicon/colors.styl` empty, `semantic/colors.styl` commented) | `@layer lexicon` (standalone OKLCH light/dark defaults + `light-dark()`) + `@layer semantic` (`.primary`, `.secondary`, `.tertiary`, `[data-mode]`, `::selection`) |
| Color System & Modes | Status tokens (`success`, `info`/`information`, `warning`, `failure`/`error`) | Valid / invalid | `.ok`, `.info`, `.warn`, `.bad` | — | — | Missing | `@layer lexicon` (`--light/dark-*-{success,info,warning,failure}`, aliases `--information`, `--error`) + `@layer utilities` |
| Color System & Modes | Derived CSS states (`--surface-subtle`, `--border-color`, `--muted`, `--focus-ring`) | Yes | Yes | Yes | — | Missing | `@layer lexicon` & `@layer semantic`: `color-mix(in oklch, ...)` and `oklch(from ...)` |
| Landmarks & Framing | `header`, `nav`, `main`, `section`, `aside`, `footer` | Container + landmarks | Navbar + `<main>` + `<footer>` | Minimal | Center / Stack / Sidebar | Broken (empty `layout.coffee`, global `nav` flex) | `@layer semantic`: `body > main` measure + `container-type: inline-size`, `header`/`footer` chrome context, flexible `nav`, `aside` |
| Landmarks & Framing | `article` (card / prose container) | Card (`header`/`footer` strips) | `.box` / prose | — | Box / Stack | Broken | `@layer semantic`: `max-inline-size: var(--copy-max-width)`, subtle card treatment via `:has(> header, > footer)` |
| Landmarks & Framing | `hr` | Subtle border rule | Styled divider | `border-block-start` | — | Missing | `@layer semantic`: `border-block-start: var(--border-width) solid var(--border-color)` |
| Typography & Prose | `h1`–`h6` (`heading` context, `text-wrap: balance`) | All 6 levels | All 6 + subtitle | `text-wrap: balance` | — | Broken (`@property inherits: false`) | `@layer lexicon` (7 levels × 4 contexts quantized to `var(--quantum)`) + `@layer semantic` classless bindings |
| Typography & Prose | `hgroup` | Yes | `<header>` + subtitle | — | — | Missing | `@layer semantic`: tight subtitle margin + muted `--copy-font` |
| Typography & Prose | `p`, `ul`, `ol`, `li`, `blockquote` (`copy` context, `text-wrap: pretty`) | Full prose | Full prose | `text-wrap: pretty` | Stack + `65ch` measure | Broken (reset stripped list markers globally) | `@layer semantic`: `disc`/`decimal` markers on prose lists (keeping `nav ul` clean), styled `blockquote`, `text-wrap: pretty` |
| Typography & Prose | `dl`, `dt`, `dd` | Styled `dt`/`dd` | `dl` | Minimal | — | Missing | `@layer semantic`: stacked `dl`, weighted `dt`, indented `dd` |
| Typography & Prose | Inline (`a`, `strong`, `em`, `small`, `mark`, `abbr[title]`, `del`, `ins`) | Full coverage | Full coverage | `mark`, `abbr` | — | Broken (`a` only, wrong token) | `@layer semantic`: `--highlight` links, `minion` `small`, `color-mix` `mark`, dotted `abbr[title]`, `del`/`ins` |
| Typography & Prose | Code & technical (`code`, `pre`, `kbd`, `samp`) | Full (`kbd` keycap, `pre` box) | `code`, `pre`, `kbd` | `pre`, `code`, `kbd` | — | Missing | `@layer semantic`: `--monospace-font`, pill `code`/`samp`, raised `kbd`, scrollable `pre` |
| Media & Figures | `figure`, `figcaption`, `<figure><table>` | `figure` + `figcaption` + table scroll | `figure` + `figcaption` | `figure`, `figcaption` | Frame | Missing | `@layer semantic`: stack spacing, `overflow-x: auto; max-inline-size: 100%;` responsive scroll container (including wide `<table>` wrapping), `minion` muted `figcaption` |
| Tables | `table`, `caption`, `thead`, `tbody`, `tfoot`, `tr`, `th`, `td` | Full table + `<figure>` scroll | Border table | `th`, `td` padding | — | Missing | `@layer semantic`: full-width collapsed `display: table; inline-size: 100%; border-collapse: collapse`, `minion` `caption`/`th`, quantized cell padding & borders; wrap wide tables in `<figure>` (or `.overflow-auto` / `.scroll-x`) for responsive horizontal scrolling |
| Interactive & Disclosure | `button`, `a[role="button"]`, `.button`, `input[type=submit\|reset\|button]`, `a[aria-disabled="true"]` | Button variants | `<button>`, `.chip` | Styled button | — | Broken (invalid `border`, `--background-color`) | `@layer semantic`: `chrome` context button, `--highlight`/`--background`, `--radius-interactive`, hover/active/`:disabled`, `a[aria-disabled="true"]` |
| Interactive & Disclosure | `details`, `summary` | Accordion card | `<details>` callout | `summary` cursor | — | Missing | `@layer semantic`: subtle bordered `details`, `chrome` pointer `summary` |
| Interactive & Disclosure | `dialog` & `::backdrop` | Modal card + backdrop | `<dialog>` modal | Centered dialog | — | Missing | `@layer semantic`: centered modal card + blurred `::backdrop` |
| Interactive & Disclosure | `progress`, `meter` | Native `accent-color` | — | — | — | Missing | `@layer semantic`: full inline width, `accent-color: var(--highlight)`, `--radius-interactive` |
| Forms & Popover Hints | `form`, `form > header\|main\|section\|footer`, `fieldset`, `legend` | Full grid + `fieldset` | Grid forms | Basic inputs | — | Missing | `@layer forms`: responsive 2-col CSS Grid, footer action bar, `fieldset`/`legend` |
| Forms & Popover Hints | `label`, `input`, `textarea`, `select`, `:-webkit-autofill` | Full controls | Full controls | Full controls | — | Missing | `@layer forms`: non-monospace `--copy-font`, theme-aware `:-webkit-autofill`, `textarea` `.shortest`..`.longest` `lh` classes |
| Forms & Popover Hints | `checkbox`, `radio`, `range` + `datalist`, `color`, `file` | Custom controls | Native + `accent-color` | Native | — | Missing | `@layer forms`: full custom `radio` and `checkbox`, `range` + `datalist` labels, `color`, `file`, consistent `:disabled` states across controls and wrapper labels |
| Forms & Popover Hints | Popover revealed hints (`[popover="hint"\|"auto"]`, `button[popovertarget]`) & error slot | Tooltip | Popover / toolbar | — | — | Missing | `@layer forms`: anchor-positioned `:is([popover="hint"], [popover="auto"]):has(+ div > label)`, `:popover-open`, reserved `1lh` error slot |
| Layout & Utilities | Every Layout (`.stack`, `.cluster`, `.sidebar`, `.switcher`, `.grid`, `.callout`) & traits | Minimal grid | `.f-row`, `.f-col`, `.box`, `.crowded`/`.spacious` | Size/radii tokens | Stack, Cluster, Sidebar, Switcher, Grid | Broken (hardcoded `border-radius`, coupled size/spacing) | `@layer utilities`: intrinsic layout primitives, `.coziest`..`.roomiest`, `.smallest`..`.largest`, `.heading`/`.copy`/`.chrome`/`.minion`, `.border-*`, `.compact`, `.loading`/`.waiting`, admonitions |
