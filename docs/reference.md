# Verve Reference

Complete reference for `@dashkite/verve` exports, CSS subpath targets, and the
5-layer CSS custom-property theming contract.

See also [Interfaces](interfaces.md),
[Semantic HTML5 Coverage Audit](semantic-audit.md), and [README](../README.md).

## application

$application \to stylesheet$

Complete 5-layer stylesheet string declaring
`@layer reset, lexicon, semantic, forms, utilities;` followed by all synchronous
baseline layers (`reset`, `lexicon`, `semantic`, `forms`, `utilities`,
`animations`). Matches the compiled `./application.css` subpath export.

```coffeescript
import assert from "@dashkite/assert"
import { application } from "@dashkite/verve"

assert application.includes "@layer reset, lexicon, semantic, forms, utilities;"
```

## all

$all \to [ stylesheet ]$

Ordered array of synchronous CSS stylesheet strings covering `@layer reset`,
`@layer lexicon`, `@layer semantic`, `@layer forms`, and `@layer utilities`
(including `animations`). Excludes the external `icons` URL string and opt-in
`compact` overrides.

```coffeescript
import assert from "@dashkite/assert"
import { all, icons } from "@dashkite/verve"

assert Array.isArray all
assert !( icons in all )
```

## reset

$reset \to stylesheet$

`@layer reset` CSS string normalizing box-sizing, margins, `min-height: 100dvh`,
responsive media, `dialog` centering, and `prefers-reduced-motion` safety.

```coffeescript
import assert from "@dashkite/assert"
import { reset } from "@dashkite/verve"

assert reset.includes "@layer reset"
```

## colors

$colors \to stylesheet$

Light/dark 3-tier OKLCH color system (`--light-{primary,secondary,tertiary}-*`,
`--dark-{primary,secondary,tertiary}-*`, `light-dark(...)`, `[data-mode]`,
`color-mix(in oklch, ...)` graduated nested surface containers
(`--surface-sunken`, `--surface-subtle`, `--surface-raised`,
`--surface-overlay`), polarity-safe `--on-{highlight,success,info,warning,failure}`
foreground tokens, `light-dark()` OKLCH `--contact-shadow` and
`--shadow-{raised,floating,overlay}` elevation tokens, and `.primary`,
`.secondary`, `.tertiary` semantic bindings).

```coffeescript
import assert from "@dashkite/assert"
import { colors } from "@dashkite/verve"

assert colors.includes "light-dark("
```

## color

$color \to stylesheet$

Alias for [`colors`](#colors) providing drop-in parity for Shadow DOM
components.

```coffeescript
import assert from "@dashkite/assert"
import { color, colors } from "@dashkite/verve"

assert color == colors
```

## typography

$typography \to stylesheet$

Four-context (`heading`, `copy`, `chrome`, `minion`) × seven-level
(`smallest`..`largest`) harmonic scale custom properties quantized to
`var(--quantum)` plus classless HTML5 typography bindings and compatibility
aliases (`--copy-font-size`, `--copy-line-height`, `--small-font-size`,
`--small-line-height`, `--small-copy-font-size`, `--large-font-size`,
`--large-line-height`, `--caption-font-size`, `--caption-line-height`,
`--first-level-heading-*`..`--sixth-level-heading-*`).

```coffeescript
import assert from "@dashkite/assert"
import { typography } from "@dashkite/verve"

assert typography.includes "--quantum"
```

## forms

$forms \to stylesheet$

`@layer forms` CSS Grid form layout (`form > main`, `form > section`,
`form > footer`), `fieldset`/`legend`, non-monospace inputs and textareas
(`.shortest`..`.longest`), `select`, custom `checkbox` and `radio`, `range` +
`datalist`, `color`, `file`, consistent `:disabled` states (`opacity: 0.5;
cursor: not-allowed` across controls and wrapper labels without double-dimming),
theme-aware `:-webkit-autofill`, admonition classes, and native Popover revealed
hints (`[popover="hint"]`, `[popover="auto"]`, `button[popovertarget]`).

```coffeescript
import assert from "@dashkite/assert"
import { forms } from "@dashkite/verve"

assert forms.includes "@layer forms"
```

## component

$component \to stylesheet$

Self-contained Shadow DOM `:host` baseline combining `@layer reset`,
`@layer lexicon`, `@layer semantic`, and `@layer utilities` with
`:host { display: block; color: var(--foreground, currentColor); }` and
inheritance-safe consumption-site fallbacks (`var(--token, <default>)`) for all
non-color lexicon tokens. `color-scheme: light dark` remains on `:root` (with
explicit `:host([data-mode="light"|"dark"])` rules) so Light DOM ancestor
`[data-mode]` values propagate into Shadow Roots cleanly.

```coffeescript
import assert from "@dashkite/assert"
import { component } from "@dashkite/verve"

assert component.includes ":host"
```

## compact

$compact \to stylesheet$

Opt-in compact density overrides inside `@layer utilities` reducing form gaps
and tightening action buttons to `6rem` (`min-width` and `min-inline-size`).

```coffeescript
import assert from "@dashkite/assert"
import { compact } from "@dashkite/verve"

assert compact.includes "min-width: 6rem"
assert compact.includes "min-inline-size: 6rem"
```

## icons

$icons \to url$

RemixIcon CDN stylesheet URL string for explicit adoption via `@dashkite/stylist`
or `<link rel="stylesheet">`. Excluded from [`all`](#all) and
[`application`](#application) so synchronous CSS adoption never triggers external
network fetches.

```coffeescript
import assert from "@dashkite/assert"
import { icons } from "@dashkite/verve"

assert icons.startsWith "https://"
```

## animations

$animations \to stylesheet$

`@layer utilities` `@keyframes spinner` and `.loading` / `.waiting` indicator
styles.

```coffeescript
import assert from "@dashkite/assert"
import { animations } from "@dashkite/verve"

assert animations.includes "@keyframes spinner"
```

## utilities

$utilities \to stylesheet$

Combined `@layer utilities` CSS string providing intrinsic layout primitives
(`.stack`, `.cluster`, `.sidebar`, `.switcher`, `.grid`, `.flow`, `.wrap`,
`.callout`, `.surface`, `.surface.interactive`, `.elevated`, `.floating`,
`.container`, `.layout`, `.overflow-auto`,
`.scroll-x`), boundary `text-box-trim` leading trim inside framed surfaces,
`.coziest`..`.roomiest`
proximity modifiers, `.smallest`..`.largest` scale modifiers,
`.heading`/`.copy`/`.chrome`/`.minion` context modifiers, alignment,
justification, orientation, `.border-*` (with automatic `--contact-shadow` on
`.surface.border-none` and `.callout.border-none`), and admonitions (`.error`,
`.warning`, `.information`, `.info`, `.success`). Semantic `<figure>` elements
also provide `overflow-x: auto; max-inline-size: 100%;` so wrapping wide
`<table>` elements in `<figure><table>` scrolls horizontally without breaking
full-width `display: table; inline-size: 100%; border-collapse: collapse`
tables.

```coffeescript
import assert from "@dashkite/assert"
import { utilities } from "@dashkite/verve"

assert utilities.includes "@layer utilities"
```

## Lexicon

$Lexicon \to namespace$

Namespace exposing individual `@layer lexicon` sheet strings: `borders`,
`colors`, `proximity`, and `typography`.

```coffeescript
import assert from "@dashkite/assert"
import { Lexicon } from "@dashkite/verve"

assert Lexicon.colors.includes "--light-primary-background"
```

## Semantic

$Semantic \to namespace$

Namespace exposing individual `@layer semantic` and `@layer reset` sheet
strings: `colors`, `layout`, `navigation` (including `nav a[aria-current]`
active link state, gradient-safe `--_state-layer` button veils with
`[data-force-state="hover"|"active"|"focus"]` hooks, `text-box-trim` optical
centering, `:has()` quantum optical padding for icon-bearing controls,
`:disabled` button/control styling, and `a[aria-disabled="true"]` disabled
links), `reset`, and `typography` (including `<dialog>` `--shadow-overlay` and
`kbd` `text-box-trim`).

```coffeescript
import assert from "@dashkite/assert"
import { Semantic } from "@dashkite/verve"

assert Semantic.typography.includes "h1"
```

## Utilities

$Utilities \to namespace$

Namespace exposing individual `@layer utilities` sheet strings (`admonitions`,
`alignment`, `borders`, `colors`, `justification`, `navigation`, `orientation`,
`proximity`, `size`, `typography`), `Types` (`layout`, `icon`), and `icons`.

```coffeescript
import assert from "@dashkite/assert"
import { Utilities } from "@dashkite/verve"

assert Utilities.Types.layout.includes ".grid"
```

## SpacingMultipliers

$SpacingMultipliers \to multipliers$

Lookup map associating the seven orthogonal proximity steps (`coziest`,
`cozier`, `cozy`, `auto`, `roomy`, `roomier`, `roomiest`) with integer `--quantum`
multipliers (`1`, `2`, `3`, `4`, `5`, `6`, `8`). Shared between
`buildProximityTokens` and `src/utilities/proximity.styl`.

```coffeescript
import assert from "@dashkite/assert"
import { SpacingMultipliers } from "@dashkite/verve"

assert.equal SpacingMultipliers.auto, 4
assert.equal SpacingMultipliers.roomiest, 8
```

## CornerProfiles

$CornerProfiles \to profiles$

Lookup map defining the seven concentric corner presets (`none`, `smallest`,
`smaller`, `small`, `round`, `rounder`, `pill`). Each preset maps `{ control,
interactive, surface }` radius values; inner profiles compute `surface`
concentrically as `calc(var(--radius-control) + var(--surface-inset))`, while
`pill` clamps `surface` between `0.75rem` and `1.25rem`.

```coffeescript
import assert from "@dashkite/assert"
import { CornerProfiles } from "@dashkite/verve"

assert.equal CornerProfiles.smaller.control, "4px"
assert.equal CornerProfiles.pill.interactive, "calc(infinity * 1px)"
```

## BorderWidths

$BorderWidths \to widths$

Lookup map defining the five named border widths (`none`: `"0px"`, `hairline`:
`"1px"`, `thin`: `"1.5px"`, `medium`: `"2px"`, `thick`: `"3px"`).

```coffeescript
import assert from "@dashkite/assert"
import { BorderWidths } from "@dashkite/verve"

assert.equal BorderWidths.hairline, "1px"
assert.equal BorderWidths.thick, "3px"
```

## buildProximityTokens

$buildProximityTokens: spacing? \to tokens$

Pure browser- and Node-safe mapper returning the eight orthogonal proximity CSS
custom properties (`--space-unit`, `--copy-margin`, `--cluster-gap`,
`--grid-gap`, `--surface-padding`, `--surface-inset`, `--gap`, `--padding`).
Defaults `spacing` to `"auto"` and falls back to `"auto"` for unrecognized or
non-own keys.

```coffeescript
import assert from "@dashkite/assert"
import { buildProximityTokens } from "@dashkite/verve"

tokens = buildProximityTokens "roomy"
assert.equal tokens[ "--copy-margin" ], "calc(5 * var(--quantum))"
assert.equal tokens[ "--cluster-gap" ], "calc(4 * var(--quantum))"
```

## buildShapeTokens

$buildShapeTokens: corners?, borders? \to tokens$

Pure browser- and Node-safe mapper returning concentric shape and border CSS
custom properties (`--radius-control`, `--radius-interactive`,
`--radius-surface`, `--border-width`). Defaults `corners` to `"smaller"` and
`borders` to `"hairline"`, falling back safely to those defaults for
unrecognized or non-own keys.

```coffeescript
import assert from "@dashkite/assert"
import { buildShapeTokens } from "@dashkite/verve"

tokens = buildShapeTokens "pill", "none"
assert.equal tokens[ "--radius-interactive" ], "calc(infinity * 1px)"
assert.equal tokens[ "--border-width" ], "0px"
```

## formatThemeCss

$formatThemeCss: tokenGroups \to css$

Formats an ordered array of token dictionaries into a pure `:root, :host` CSS
custom-property block (`:root, :host {\n  --name: value;\n}\n`). Preserves
group and key insertion order, skips `null` or `undefined` groups and values,
and deduplicates `--quantum` by emitting only the first defined `--quantum`
declaration.

```coffeescript
import assert from "@dashkite/assert"
import {
  buildProximityTokens
  buildShapeTokens
  formatThemeCss
} from "@dashkite/verve"

css = formatThemeCss [
  { "--quantum": "0.25rem" }
  buildProximityTokens "auto"
  { "--quantum": "999px" }
  buildShapeTokens "smaller", "hairline"
]
assert css.startsWith ":root, :host {\n  --quantum: 0.25rem;"
assert !( css.includes "999px" )
```
