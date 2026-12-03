import fs from "node:fs/promises"
import path from "node:path"
import assert from "@dashkite/assert"
import { test } from "@dashkite/amen"
import Verve, {
  all
  animations
  application
  color
  colors
  compact
  component
  forms
  icons
  Lexicon
  reset
  Semantic
  typography
  utilities
  Utilities
} from "../src"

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
  "--surface-subtle"
  "--border-color"
  "--muted"
  "--focus-ring"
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

        assert !( /article:has\([^)]*article\s*>/.test css ),
          "Stylus mangled article:has(> header, > footer)"
        assert ( /article:has\([^)]*> header/.test css ) &&
          ( /article:has\([^)]*> footer/.test css ),
          "missing article:has(> header) or article:has(> footer)"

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
        return

  ]
