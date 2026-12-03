# Verve

*Universal CSS*

[![Hippocratic License HL3-CORE](https://img.shields.io/static/v1?label=Hippocratic%20License&message=HL3-CORE&labelColor=5e2751&color=bc8c3d)](https://firstdonoharm.dev/version/3/0/core.html)

`@dashkite/verve` is a universal HTML5 and Shadow DOM stylesheet baseline built
around five explicit CSS cascade layers:

```css
@layer reset, lexicon, semantic, forms, utilities;
```

It works standalone with sensible OKLCH light/dark defaults and seamlessly
accepts pure `:root, :host` CSS custom-property themes for colors, four-context
`--quantum`-aligned typography scales, orthogonal proximity spacing, and
concentric corners and borders.

## Usage

### Document Stylesheet

Import `@dashkite/verve/application.css` (or serve `build/browser/src/application.css`):

```html
<link rel="stylesheet" href="/verve/application.css">
```

### Shadow DOM & Constructable Stylesheets

Import synchronous CSS strings (or the explicit `icons` URL) and attach them
via `@dashkite/stylist`:

```coffeescript
import { component, forms, icons } from "@dashkite/verve"
import * as Stylist from "@dashkite/stylist"

Stylist.sheets shadowRoot, [ component, forms ]
```

## Documentation

- [Interfaces](docs/interfaces.md) — Public and internal module boundaries
- [Reference](docs/reference.md) — Complete export signatures and examples
- [Semantic HTML5 Coverage Audit](docs/semantic-audit.md) — Reference cross-audit
  against Pico CSS, Missing.css, Open Props Normalize, and Every Layout
