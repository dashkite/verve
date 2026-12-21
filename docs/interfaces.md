# Verve Interfaces

This document defines the architectural boundaries for `@dashkite/verve`.
For complete signatures, CSS layer contracts, and usage examples, read
[Reference](reference.md), [Semantic HTML5 Coverage Audit](semantic-audit.md),
and [README](../README.md).

## Public Interface

The public interface contains the JavaScript stylesheet exports, CSS
entrypoints, and CSS custom-property theming contract exposed to external
consumers such as `@dashkite/vellum`, `@dashkite/arbor`, and document-level
stylesheets. Callers at this boundary are untrusted; exported stylesheets and
subpath targets are immutable, self-contained, and strictly scoped to universal
HTML5 and Shadow DOM `:host` semantics (`HL3-CORE`).

- **Document Stylesheet Subpath (`package.json` `exports`)**:
  - [`./application.css`](reference.md#application): Compiled 5-layer
    document CSS (`@layer reset, lexicon, semantic, forms, utilities;`).
- **Token Mapper Subpath (`package.json` `exports`)**:
  - [`./tokens`](reference.md#buildproximitytokens): Pure browser- and Node-safe
    ESM subpath exporting [`SpacingMultipliers`](reference.md#spacingmultipliers),
    [`CornerProfiles`](reference.md#cornerprofiles),
    [`BorderWidths`](reference.md#borderwidths),
    [`buildProximityTokens`](reference.md#buildproximitytokens),
    [`buildShapeTokens`](reference.md#buildshapetokens), and
    [`formatThemeCss`](reference.md#formatthemecss).
- **Root Module Exports (`src/index.coffee`)**:
  - [`reset`](reference.md#reset): `@layer reset` baseline stylesheet string.
  - [`colors`](reference.md#colors) and [`color`](reference.md#color): Light/dark
    3-tier OKLCH color tokens, graduated surface containers (`--surface-sunken`,
    `--surface-subtle`, `--surface-raised`, `--surface-overlay`), polarity-safe
    `--on-*` foreground tokens, `--contact-shadow` and `--shadow-*` elevation
    tokens, and `.primary`/`.secondary`/`.tertiary` semantic bindings.
  - [`typography`](reference.md#typography): 4-context `--quantum` harmonic
    scales and classless HTML5 typography bindings, keeping `quantized-scale`
    defaults on `:root` while binding `var(...)` compatibility aliases on
    `:root, :host` for Shadow DOM scale isolation.
  - [`forms`](reference.md#forms): `@layer forms` CSS Grid layouts, controls,
    theme-aware autofill, and Popover revealed-hint styles.
  - [`component`](reference.md#component): Self-contained Shadow DOM `:host`
    baseline stylesheet (`reset`, `lexicon`, `semantic`, `utilities`). All
    consumed non-color lexicon tokens (`--quantum`, `--border-width`,
    `--radius-*`, `--surface-padding`, `--cluster-gap`, `--grid-gap`,
    `--copy-margin`, font roles, and scale variables) carry inheritance-safe
    consumption-site fallbacks (`var(--token, <default>)`) so standalone Shadow
    DOM roots render with proper geometry and typography without clobbering
    Light DOM `:root` overrides. `color-scheme: light dark` is intentionally
    declared on `:root` rather than bare `:host` (with explicit
    `:host([data-mode="light"|"dark"])` overrides) so Light DOM
    `[data-mode="dark"|"light"]` ancestors propagate `color-scheme` across
    Shadow Root boundaries without `:host` resetting it.
  - [`compact`](reference.md#compact): Compact form/button density overrides.
  - [`icons`](reference.md#icons): RemixIcon stylesheet URL string (excluded
    from `all`).
  - [`animations`](reference.md#animations): `@keyframes spinner` and
    `.loading` / `.waiting` indicators.
  - [`utilities`](reference.md#utilities): `@layer utilities` intrinsic layout
    primitives, proximity, scale, borders, and admonition classes.
  - [`all`](reference.md#all): Ordered array of synchronous CSS layer strings
    excluding `icons` and `compact`.
  - [`application`](reference.md#application): Complete 5-layer stylesheet string
    matching `application.css`.
  - [`Lexicon`](reference.md#lexicon), [`Semantic`](reference.md#semantic),
    and [`Utilities`](reference.md#utilities): Structured layer namespaces.
  - [`SpacingMultipliers`](reference.md#spacingmultipliers),
    [`CornerProfiles`](reference.md#cornerprofiles), and
    [`BorderWidths`](reference.md#borderwidths): Canonical proximity,
    concentric corner-profile, and border-width token lookup tables.
  - [`buildProximityTokens`](reference.md#buildproximitytokens): Pure mapper
    converting a spacing step (`coziest`..`roomiest`, defaulting to `"auto"`)
    into orthogonal `:root, :host` proximity custom properties.
  - [`buildShapeTokens`](reference.md#buildshapetokens): Pure mapper converting
    a corner profile (`none`..`pill`, defaulting to `"smaller"`) and border
    width (`none`..`thick`, defaulting to `"hairline"`) into concentric shape
    custom properties.
  - [`formatThemeCss`](reference.md#formatthemecss): Pure formatter emitting
    `:root, :host` CSS custom-property declarations while preserving group/key
    order and keeping only the first defined `--quantum` declaration.

## Internal Interfaces

Internal interfaces represent cross-module boundaries between internal
stylesheet layer modules (`src/lexicon/index.coffee`, `src/semantic/index.coffee`,
`src/utilities/index.coffee`, and `src/utilities/types/index.coffee`) aggregated
by `src/index.coffee`. Callers at these internal boundaries are trusted and
assume Stylus compilation and layer ordering contracts are already satisfied.

- **Layer Aggregators**:
  - [`Lexicon`](reference.md#lexicon): Exposes `borders`, `colors`,
    `proximity`, and `typography` custom-property layer sheets.
  - [`Semantic`](reference.md#semantic): Exposes `colors`, `layout`,
    `navigation`, `reset`, and `typography` semantic HTML5 sheets.
  - [`Utilities`](reference.md#utilities): Exposes `admonitions`, `alignment`,
    `borders`, `colors`, `icons`, `justification`, `navigation`, `orientation`,
    `proximity`, `size`, `typography`, and `Types` (`layout`, `icon`).

## Boundary Evolution

Boundaries are fluid during active development. Authors MAY adjust boundaries
provided they update the Contract Triad in lockstep:

1. **Code**: Update Stylus layer modules, `src/index.coffee` exports, or
   `package.json` `exports`.
2. **Tests**: Update token-parity assertions (`test/tokens.coffee`), property
   invariants (`test/invariants.coffee`), purity checks (`test/purity.coffee`),
   and Lookbook browser checks (`test/lookbook.coffee`).
3. **Documentation**: Update [interfaces.md](interfaces.md),
   [reference.md](reference.md), and [README](../README.md).
