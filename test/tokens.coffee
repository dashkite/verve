import fs from "node:fs/promises"
import path from "node:path"
import assert from "@dashkite/assert"
import { test } from "@dashkite/amen"
import Verve, {
  all
  animations
  application
  BorderWidths
  buildProximityTokens
  buildShapeTokens
  color
  colors
  compact
  component
  CornerProfiles
  formatThemeCss
  forms
  icons
  Lexicon
  reset
  Semantic
  SpacingMultipliers
  typography
  utilities
  Utilities
} from "../src"
import TokensSubpath from "../src/tokens"

tiers = [ "primary", "secondary", "tertiary" ]
modes = [ "light", "dark" ]
slots = [
  "background"
  "foreground"
  "accent"
  "highlight"
  "success"
  "info"
  "warning"
  "failure"
]
gradientRoles = [ "backdrop", "surface", "interactive" ]
contexts = [ "heading", "copy", "chrome", "minion" ]
levels = [
  "smallest"
  "smaller"
  "small"
  "default"
  "large"
  "larger"
  "largest"
]

requiredTokens = [
  "--quantum"
  "--foreground"
  "--background"
  "--accent"
  "--highlight"
  "--success"
  "--info"
  "--warning"
  "--failure"
  "--information"
  "--error"
  "--surface-sunken"
  "--surface-subtle"
  "--surface-raised"
  "--surface-overlay"
  "--border-color"
  "--muted"
  "--focus-ring"
  "--on-highlight"
  "--on-success"
  "--on-info"
  "--on-warning"
  "--on-failure"
  "--on-information"
  "--on-error"
  "--contact-shadow"
  "--shadow-raised"
  "--shadow-floating"
  "--shadow-overlay"
  "--backdrop-gradient"
  "--surface-gradient"
  "--interactive-gradient"
  "--heading-font"
  "--brand-font"
  "--copy-font"
  "--minion-font"
  "--label-font"
  "--monospace-font"
  "--base-font"
  "--copy-font-size"
  "--copy-line-height"
  "--small-font-size"
  "--small-line-height"
  "--small-copy-font-size"
  "--large-font-size"
  "--large-line-height"
  "--caption-font-size"
  "--caption-line-height"
  "--first-level-heading-font-size"
  "--sixth-level-heading-line-height"
  "--space-unit"
  "--copy-margin"
  "--cluster-gap"
  "--grid-gap"
  "--surface-padding"
  "--surface-padding-block"
  "--heading-margin-start"
  "--heading-margin-after"
  "--copy-max-width"
  "--copy-min-width"
  "--gap"
  "--padding"
  "--border-width"
  "--border-thinnest"
  "--border-thickest"
  "--radius-control"
  "--radius-interactive"
  "--radius-surface"
  "--radius-pill"
  "--radius-smallest"
  "--radius-roundest"
]

forbiddenSelectors = [
  ".page"
  ".view"
  ".logo"
  ".tag"
  ".badge"
  ".error-banner"
  "[data-archetype]"
  "::part(L2)"
]

buildTierTokens = ->
  tokens = []
  for tier in tiers
    for slot in slots
      tokens.push "--#{ tier }-#{ slot }"
      for mode in modes
        tokens.push "--#{ mode }-#{ tier }-#{ slot }"
    for role in gradientRoles
      tokens.push "--#{ tier }-#{ role }-gradient"
  tokens

buildScaleTokens = ->
  tokens = []
  for context in contexts
    for level in levels
      tokens.push "--#{ level }-#{ context }-line-height"
      tokens.push "--#{ level }-#{ context }-font-size"
  tokens

readApplicationCss = ->
  cssPath = path.resolve "build/browser/src/application.css"
  await fs.readFile cssPath, "utf8"

isNonEmptyString = ( value ) ->
  ( typeof value == "string" ) && ( value.length > 0 )

export default ->
  test "Exports & Token Parity", [

    test "exports named and default synchronous sheets plus icons URL", ->
      assert isNonEmptyString reset
      assert ( isNonEmptyString colors ) && ( color == colors )
      assert isNonEmptyString typography
      assert isNonEmptyString forms
      assert ( typeof component == "string" ) && ( component.includes ":host" )
      assert ( typeof compact == "string" ) && ( compact.includes "6rem" )
      assert ( typeof animations == "string" )
      assert ( typeof utilities == "string" )
      assert ( typeof application == "string" )
      assert icons.startsWith "https://"
      assert ( Lexicon? ) && ( Semantic? ) && ( Utilities? )
      assert ( Verve.all == all ) && ( Verve.icons == icons )
      assert ( Array.isArray all ) && ( all.length > 0 )
      assert !( icons in all ), "icons URL must not be inside all"
      for sheet in all
        assert ( typeof sheet == "string" )
        assert !( sheet.startsWith "https://" )
      return

    test "compiles application.css with 5-layer cascade and no @property", ->
      css = await readApplicationCss()
      layerOrder = "@layer reset, lexicon, semantic, forms, utilities;"
      assert ( css.includes layerOrder ), "missing layer order header"
      for name in [ "reset", "lexicon", "semantic", "forms", "utilities" ]
        assert ( css.includes "@layer #{ name }" ), "missing @layer #{ name }"
      assert !( css.includes "@property" ), "must not emit @property"
      assert ( css.includes "color-scheme: light dark" )
      assert ( css.includes "light-dark(" )
      assert ( css.includes "color-mix(in oklch," )
      assert ( css.includes "oklch(from " )
      assert ( css.includes "round(nearest," )
      assert ( css.includes "calc(infinity * 1px)" )
      return

    test "satisfies 100% Vellum, Arbor, and Posh token parity", ->
      css = await readApplicationCss()
      expected = [
        requiredTokens...
        buildTierTokens()...
        buildScaleTokens()...
      ]
      for token in expected
        assert ( css.includes token ), "missing CSS token #{ token }"
      return

    test "includes modern forms, Popover hints, and HL3-CORE purity", ->
      css = await readApplicationCss()
      assert ( css.includes "[popover=\"hint\"]" )
      assert ( css.includes "[popover=\"auto\"]" )
      assert ( css.includes "button[popovertarget]" )
      assert ( css.includes ":-webkit-autofill" )
      assert ( css.includes "var(--background)" )
      assert !( css.includes "#000 inset" ), "autofill must not use #000"
      assert ( css.includes "input[type=\"radio\"]" )
      assert ( css.includes "textarea.longest" )
      for disabledSel in [
        "input[type=\"checkbox\"]:disabled"
        "label:has(> input[type=\"checkbox\"]:disabled)"
        "label > input[type=\"checkbox\"]:disabled"
        "input[type=\"radio\"]:disabled"
        "label:has(> input[type=\"radio\"]:disabled)"
        "label > input[type=\"radio\"]:disabled"
        "input[type=\"range\"]:disabled"
        "input[type=\"color\"]:disabled"
        "input[type=\"file\"]:disabled"
        "label:has(> input[type=\"file\"]:disabled)"
        "label > input[type=\"file\"]:disabled"
      ]
        assert ( forms.includes disabledSel ),
          "forms missing disabled selector #{ disabledSel }"
        assert ( css.includes disabledSel ),
          "application.css missing disabled selector #{ disabledSel }"
      assert ( Semantic.navigation.includes "a[aria-disabled=\"true\"]" ),
        "Semantic.navigation missing a[aria-disabled=\"true\"]"
      assert ( css.includes "a[aria-disabled=\"true\"]" ),
        "application.css missing a[aria-disabled=\"true\"]"
      assert ( Semantic.navigation.includes "pointer-events: none;" ),
        "Semantic.navigation missing pointer-events: none on disabled links"
      for selector in forbiddenSelectors
        assert !( css.includes selector ), "HL3-CORE violation: #{ selector }"
      return

    test "eliminates cycles, quoted vars, mangled selectors, and layer leaks",
      ->
        css = await readApplicationCss()
        cyclic = /--([a-z0-9-]+)\s*:\s*var\(\s*--\1\s*\)/i
        assert !( cyclic.test css ), "found self-referential CSS variable"

        for [ name, sheet ] in [
          [ "application.css", css ]
          [ "utilities", utilities ]
          [ "component", component ]
          [ "Utilities.size", Utilities.size ]
        ]
          assert !( sheet.includes "var(--\"" ),
            "found quoted var(--\"...\") in #{ name }"

        assert !( Semantic.layout.includes "article:has(" ),
          "Semantic.layout must not style bare article as card"
        assert !( Semantic.layout.includes "container-type: inline-size" ),
          "Semantic.layout must not set default container-type: inline-size"
        assert ( Utilities.Types.layout.includes ".surface" ) &&
          ( Utilities.Types.layout.includes "var(--surface-gradient, none)" ) &&
          ( Utilities.Types.layout.includes "var(--surface-padding, 1rem)" ),
          "Utilities.Types.layout must emit .surface with gradient and padding"
        assert ( Utilities.Types.layout.includes ".container" ) &&
          ( Utilities.Types.layout.includes "container-type: inline-size" ),
          "Utilities.Types.layout must emit opt-in .container"
        assert ( Utilities.Types.layout.includes ":not(dialog)" ),
          "Utilities.Types.layout must preserve dialog margin: auto"
        for level in [
          "smallest", "smaller", "small"
          "large", "larger", "largest"
        ]
          assert ( Utilities.size.includes ":host(.#{ level })" ),
            "Utilities.size missing :host(.#{ level })"
        subSupRe = /sub,\s*sup\s*\{[^}]*line-height:\s*0/
        assert ( subSupRe.test Semantic.typography ),
          "Semantic.typography missing sub/sup line-box safety"
        assert ( /kbd\s*\{[^}]*line-height:\s*1/.test Semantic.typography ),
          "Semantic.typography missing kbd line-box safety"
        assert !( Utilities.borders.includes "--border-width: 0px" ),
          "Utilities.borders must not set --border-width: 0px on .border-none"

        assert !( /input:not\([^)]*:(?:invalid|focus|disabled)/.test css ),
          "Stylus injected pseudo-class inside :not()"
        assert !( /popover="hint":popover-open/.test css ),
          "Stylus injected :popover-open inside :is()"
        broadLabel = /(?:^|[}\s]):has\(label\)\s*~\s*div:last-child/m
        assert !( broadLabel.test css ),
          "broad :has(label) ~ div:last-child leaks to Light DOM"
        assert ( css.includes ":host div:has(> label)" ) &&
          ( css.includes ":host slot[name=\"label\"] ~ div:last-child" ) &&
          ( css.includes ".field > slot[name=\"label\"] ~ div:last-child" ),
          "missing :host or .field slot/label selectors in forms/field"
        assert !( /:[a-z-]+\([^){}]*\{/i.test css ),
          "found unbalanced '(' in CSS selector prelude"

        layerOrder = "@layer reset, lexicon, semantic, forms, utilities;"
        headerCount = ( css.split layerOrder ).length - 1
        assert ( headerCount == 1 ),
          "expected 1 @layer order header in application.css, got #{
            headerCount
          }"

        standalone = [
          [ "reset", reset ]
          [ "colors", colors ]
          [ "typography", typography ]
          [ "forms", forms ]
          [ "compact", compact ]
          [ "animations", animations ]
          [ "component", component ]
          [ "utilities", utilities ]
          [ "application", application ]
        ]
        for [ name, sheet ] in standalone
          assert ( sheet.includes layerOrder ),
            "#{ name } missing standalone @layer order header"
        for [ name, sheet ] in ( Object.entries Lexicon )
          assert ( sheet.includes layerOrder ),
            "Lexicon.#{ name } missing @layer order header"
        for [ name, sheet ] in ( Object.entries Semantic )
          assert ( sheet.includes layerOrder ),
            "Semantic.#{ name } missing @layer order header"
        for [ name, sheet ] in ( Object.entries Utilities )
          if ( typeof sheet == "string" ) && !( sheet.startsWith "https://" )
            assert ( sheet.includes layerOrder ),
              "Utilities.#{ name } missing @layer order header"
        for [ name, sheet ] in ( Object.entries Utilities.Types )
          assert ( sheet.includes layerOrder ),
            "Utilities.Types.#{ name } missing @layer order header"

        assert !( Utilities.navigation.includes "background:" ),
          "Utilities.navigation shadows .button background"
        assert !( Utilities.navigation.includes "cursor:" ),
          "Utilities.navigation shadows .button cursor"
        assert ( css.includes "display: table;" ) &&
          ( css.includes "border-collapse: collapse;" ),
          "table must preserve display: table and border-collapse: collapse"
        assert ( css.includes ".overflow-auto" ) &&
          ( css.includes ".scroll-x" ),
          "missing .overflow-auto / .scroll-x layout utilities"
        assert ( css.includes "~ div:last-child:not(:has(input))" ),
          "forms/field ~ div:last-child must exclude form controls"

        for [ name, sheet ] in [
          [ "Semantic.colors", Semantic.colors ]
          [ "Semantic.navigation", Semantic.navigation ]
          [ "Utilities.colors", Utilities.colors ]
        ]
          assert !( /background:\s*var\(--background/.test sheet ),
            "#{ name } must use background-color, not background shorthand"
        assert !( /(?:^|[;{\s])background\s*:/.test Semantic.navigation ),
          "Semantic.navigation must not use background shorthand"
        assert !( /(?:^|[;{\s])background\s*:/.test Utilities.colors ),
          "Utilities.colors must not use background shorthand"

        assert !( /(?:^|[;{\s])background(?:-color|-image)?\s*:/.test compact ),
          "compact.styl must not reset button background"
        assert !( /(?:^|[;{\s])color\s*:/.test compact ),
          "compact.styl must not reset button color"

        for sel in [
          "button[type=\"submit\"]"
          "input[type=\"submit\"]"
          "button.primary"
          "a[role=\"button\"].primary"
          ".button.primary"
        ]
          assert ( Semantic.navigation.includes sel ),
            "missing elevated CTA selector #{ sel } in Semantic.navigation"
        assert (
          Semantic.navigation.includes "var(--interactive-gradient, none)"
        ),
          "missing --interactive-gradient in Semantic.navigation"
        assert (
          Semantic.navigation.includes "linear-gradient(var(--_state-layer)"
        ),
          "missing composable --_state-layer veil on buttons"
        assert !( Semantic.navigation.includes "filter: brightness(" ),
          "elevated CTA buttons must not mutate foreground ink via brightness"
        assert (
          Semantic.navigation.includes "[data-force-state=\"hover\"]"
        ),
          "missing [data-force-state=\"hover\"] inspection hook"
        assert ( Semantic.navigation.includes "text-box-trim: trim-both" ),
          "missing text-box-trim optical leading trim on buttons"
        iconHasPattern = /:has\(>\s*:is\(\.icon,\s*svg,\s*named-icon\)/
        assert ( iconHasPattern.test Semantic.navigation ),
          "missing :has() optical padding rules for icon-bearing controls"
        assert ( Semantic.colors.includes "var(--backdrop-gradient, none)" ),
          "missing --backdrop-gradient in Semantic.colors"
        assert ( Semantic.colors.includes "background-repeat: no-repeat;" ),
          "missing background-repeat: no-repeat in Semantic.colors"
        assert ( Semantic.colors.includes "min(100%, 64rem)" ),
          "missing background-size 100% min(100%, 64rem) in Semantic.colors"
        return

    test "exports shared token mappers via named, default, and subpath", ->
      assert ( Verve.SpacingMultipliers == SpacingMultipliers )
      assert ( Verve.CornerProfiles == CornerProfiles )
      assert ( Verve.BorderWidths == BorderWidths )
      assert ( Verve.buildProximityTokens == buildProximityTokens )
      assert ( Verve.buildShapeTokens == buildShapeTokens )
      assert ( Verve.formatThemeCss == formatThemeCss )
      assert ( TokensSubpath.SpacingMultipliers == SpacingMultipliers )
      assert ( TokensSubpath.CornerProfiles == CornerProfiles )
      assert ( TokensSubpath.BorderWidths == BorderWidths )
      assert ( TokensSubpath.buildProximityTokens == buildProximityTokens )
      assert ( TokensSubpath.buildShapeTokens == buildShapeTokens )
      assert ( TokensSubpath.formatThemeCss == formatThemeCss )
      assert.deepEqual SpacingMultipliers, {
        coziest: 1
        cozier: 2
        cozy: 3
        auto: 4
        roomy: 5
        roomier: 6
        roomiest: 8
      }
      assert.deepEqual ( Object.keys CornerProfiles ), [
        "none"
        "smallest"
        "smaller"
        "small"
        "round"
        "rounder"
        "pill"
      ]
      assert.deepEqual BorderWidths, {
        none: "0px"
        hairline: "1px"
        thin: "1.5px"
        medium: "2px"
        thick: "3px"
      }
      return

    test "maps all 7 spacing steps and defaults via buildProximityTokens", ->
      assert.deepEqual buildProximityTokens(), ( buildProximityTokens "auto" )
      assert.deepEqual ( buildProximityTokens undefined ),
        ( buildProximityTokens "auto" )
      assert.deepEqual ( buildProximityTokens "unknown" ),
        ( buildProximityTokens "auto" )
      assert.deepEqual ( buildProximityTokens "toString" ),
        ( buildProximityTokens "auto" )
      assert.deepEqual ( buildProximityTokens null ),
        ( buildProximityTokens "auto" )

      expectedSteps = [
        [ "coziest", 1, "min(calc(0.25 * var(--quantum)), 0.5lvw)", 1 ]
        [ "cozier", 2, "min(calc(0.5 * var(--quantum)), 1lvw)", 1 ]
        [ "cozy", 3, "min(calc(0.75 * var(--quantum)), 1.5lvw)", 2 ]
        [ "auto", 4, "min(var(--quantum), 2lvw)", 3 ]
        [ "roomy", 5, "min(calc(1.25 * var(--quantum)), 2.5lvw)", 4 ]
        [ "roomier", 6, "min(calc(1.5 * var(--quantum)), 3lvw)", 5 ]
        [ "roomiest", 8, "min(calc(2 * var(--quantum)), 4lvw)", 7 ]
      ]
      for [ step, m, spaceUnit, cluster ] in expectedSteps
        assert.deepEqual ( buildProximityTokens step ), {
          "--space-unit": spaceUnit
          "--copy-margin": "calc(#{ m } * var(--quantum))"
          "--cluster-gap": "calc(#{ cluster } * var(--quantum))"
          "--grid-gap": "calc(#{ m } * var(--quantum))"
          "--surface-padding": "calc(#{ m } * var(--quantum))"
          "--surface-inset": "var(--surface-padding)"
          "--gap": "var(--grid-gap)"
          "--padding": "var(--surface-padding)"
        }
      return

    test "maps all 7 corners and 5 borders via buildShapeTokens", ->
      assert.deepEqual buildShapeTokens(),
        ( buildShapeTokens "smaller", "hairline" )
      assert.deepEqual ( buildShapeTokens undefined, undefined ),
        ( buildShapeTokens "smaller", "hairline" )
      assert.deepEqual ( buildShapeTokens "unknown", "constructor" ),
        ( buildShapeTokens "smaller", "hairline" )
      assert.deepEqual ( buildShapeTokens null, null ),
        ( buildShapeTokens "smaller", "hairline" )

      concentric = "calc(var(--radius-control) + var(--surface-inset))"
      pillSurface =
        "clamp(0.75rem, calc(var(--radius-control) + var(--surface-inset)), " +
          "1.25rem)"
      expectedCorners = [
        [ "none", "0px", "0px", "0px" ]
        [ "smallest", "2px", "2px", concentric ]
        [ "smaller", "4px", "0.5rem", concentric ]
        [ "small", "0.5rem", "0.5rem", concentric ]
        [ "round", "0.75rem", "1rem", concentric ]
        [ "rounder", "1rem", "1.5rem", concentric ]
        [ "pill", "0.5rem", "calc(infinity * 1px)", pillSurface ]
      ]
      for [ profile, control, interactive, surface ] in expectedCorners
        assert.deepEqual ( buildShapeTokens profile ), {
          "--radius-control": control
          "--radius-interactive": interactive
          "--radius-surface": surface
          "--border-width": "1px"
        }

      expectedBorders = [
        [ "none", "0px" ]
        [ "hairline", "1px" ]
        [ "thin", "1.5px" ]
        [ "medium", "2px" ]
        [ "thick", "3px" ]
      ]
      for [ widthName, widthValue ] in expectedBorders
        assert.deepEqual ( buildShapeTokens "smaller", widthName ), {
          "--radius-control": "4px"
          "--radius-interactive": "0.5rem"
          "--radius-surface": concentric
          "--border-width": widthValue
        }
      return

    test "formats :root, :host CSS and deduplicates --quantum", ->
      css = formatThemeCss [
        { "--quantum": "0.25rem" }
        ( buildProximityTokens "auto" )
        { "--quantum": "999px", "--copy-font": "sans-serif" }
        ( buildShapeTokens "pill", "thin" )
      ]
      expectedLines = [
        ":root, :host {"
        "  --quantum: 0.25rem;"
        "  --space-unit: min(var(--quantum), 2lvw);"
        "  --copy-margin: calc(4 * var(--quantum));"
        "  --cluster-gap: calc(3 * var(--quantum));"
        "  --grid-gap: calc(4 * var(--quantum));"
        "  --surface-padding: calc(4 * var(--quantum));"
        "  --surface-inset: var(--surface-padding);"
        "  --gap: var(--grid-gap);"
        "  --padding: var(--surface-padding);"
        "  --copy-font: sans-serif;"
        "  --radius-control: 0.5rem;"
        "  --radius-interactive: calc(infinity * 1px);"
        "  --radius-surface: clamp(0.75rem, calc(var(--radius-control) + " +
          "var(--surface-inset)), 1.25rem);"
        "  --border-width: 1.5px;"
        "}"
        ""
      ]
      assert.equal css, ( expectedLines.join "\n" )
      assert !( css.includes "@import" )
      assert !( css.includes "@property" )

      assert.equal formatThemeCss(), ":root, :host {\n\n}\n"
      assert.equal ( formatThemeCss []), ":root, :host {\n\n}\n"
      edgeCss = formatThemeCss [
        null
        undefined
        {}
        { "--quantum": undefined, "--skipped": null }
        { "--quantum": "0.25rem" }
        { "--quantum": "0.5rem", "--accent": "oklch(0.6 0.2 260)" }
      ]
      expectedEdgeLines = [
        ":root, :host {"
        "  --quantum: 0.25rem;"
        "  --accent: oklch(0.6 0.2 260);"
        "}"
        ""
      ]
      assert.equal edgeCss, ( expectedEdgeLines.join "\n" )
      return

  ]
