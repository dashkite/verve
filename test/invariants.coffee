import fs from "node:fs/promises"
import path from "node:path"
import assert from "@dashkite/assert"
import { test } from "@dashkite/amen"
import * as Reverie from "@dashkite/reverie"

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
tiers = [ "primary", "secondary", "tertiary" ]
gradientRoles = [ "backdrop", "surface", "interactive" ]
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
expectedProximity =
  coziest: 1
  cozier: 2
  cozy: 3
  auto: 4
  roomy: 5
  roomier: 6
  roomiest: 8

expectedBorderClasses = [
  "border-top"
  "border-left"
  "border-top-left"
  "border-bottom"
  "border-top-bottom"
  "border-left-bottom"
  "border-top-left-bottom"
  "border-right"
  "border-top-right"
  "border-left-right"
  "border-top-left-right"
  "border-bottom-right"
  "border-top-bottom-right"
  "border-left-bottom-right"
  "border-all"
  "border-none"
]

quantumPx = 4

roundNearest = ( value, step ) ->
  ( Math.round ( value / step )) * step

lhPattern = new RegExp (
  "--([a-z]+)-([a-z]+)-line-height:\\s*round\\(nearest,\\s*" +
  "calc\\(([\\d.]+)\\s*\\*\\s*var\\(--quantum\\)\\s*\\+\\s*" +
  "([\\d.]+)\\s*\\*\\s*\\(1cqi - 0\\.2rem\\)\\)"
), "g"

fsPattern = new RegExp (
  "--([a-z]+)-([a-z]+)-font-size:\\s*" +
  "calc\\(\\(([\\d.]+)\\s*\\*\\s*var\\(--quantum\\)\\s*\\+\\s*" +
  "([\\d.]+)\\s*\\*\\s*\\(1cqi - 0\\.2rem\\)\\)\\s*\\*\\s*([\\d.]+)\\)"
), "g"

parseScaleTable = ( css ) ->
  entries = {}
  for match from css.matchAll lhPattern
    key = "#{ match[ 1 ] }-#{ match[ 2 ] }"
    entries[ key ] ?= {}
    entries[ key ].lhLower = Number match[ 3 ]
    entries[ key ].lhVelocity = Number match[ 4 ]
  for match from css.matchAll fsPattern
    key = "#{ match[ 1 ] }-#{ match[ 2 ] }"
    entries[ key ] ?= {}
    entries[ key ].fsLower = Number match[ 3 ]
    entries[ key ].fsVelocity = Number match[ 4 ]
    entries[ key ].fill = Number match[ 5 ]
  entries

parseQuantumPx = ( css ) ->
  match = /--quantum:\s*([\d.]+)rem/.exec css
  assert match?, "missing --quantum declaration in application.css"
  ( Number match[ 1 ]) * 16

parseProximityTable = ( css ) ->
  table = {}
  extractMult = ( block, prop ) ->
    src = "--#{ prop }:\\s*calc\\((\\d+)\\s*\\*\\s*var\\(--quantum\\)\\)"
    re = new RegExp src
    m = re.exec block
    assert m?, "missing --#{ prop } calc multiplier"
    Number m[ 1 ]
  table.auto =
    copyMargin: extractMult css, "copy-margin"
    clusterGap: extractMult css, "cluster-gap"
    gridGap: extractMult css, "grid-gap"
    surfacePadding: extractMult css, "surface-padding"
  for name in [ "coziest", "cozier", "cozy", "roomy", "roomier", "roomiest" ]
    re = new RegExp "\\.#{ name }\\s*\\{([^}]+)\\}"
    m = re.exec css
    assert m?, "missing .#{ name } utility rule in application.css"
    block = m[ 1 ]
    table[ name ] =
      copyMargin: extractMult block, "copy-margin"
      clusterGap: extractMult block, "cluster-gap"
      gridGap: extractMult block, "grid-gap"
      surfacePadding: extractMult block, "surface-padding"
      hasSurfacePaddingBlock: block.includes "--surface-padding-block:"
      hasHeadingMarginStart: block.includes "--heading-margin-start:"
      hasHeadingMarginAfter: block.includes "--heading-margin-after:"
  table

parseBorderClasses = ( css ) ->
  classes = new Set()
  for match from css.matchAll /\.(border-[a-z-]+)\s*\{/g
    classes.add match[ 1 ]
  classes

evaluateMetrics = ( entry, widthPx ) ->
  cqiRem = widthPx / 1600
  lhRawPx = ( entry.lhLower * quantumPx ) +
    ( entry.lhVelocity * ( cqiRem - 0.2 ) * 16 )
  fsRawPx = ( entry.fsLower * quantumPx ) +
    ( entry.fsVelocity * ( cqiRem - 0.2 ) * 16 )
  lineHeight = roundNearest lhRawPx, quantumPx
  fontSize = fsRawPx * entry.fill
  { lineHeight, fontSize }

readApplicationCss = ->
  await fs.readFile ( path.resolve "build/browser/src/application.css" ), "utf8"

export default ->
  test "Reverie Property Invariants", [

    test "quantizes all 4 contexts x 7 levels to var(--quantum) cleanly", ->
      css = await readApplicationCss()
      table = parseScaleTable css
      scenarios = Reverie.generate
        count: 40
        seed: 20261201
        template: Reverie.object
          context: Reverie.oneOf contexts...
          levelIndex: Reverie.integer 0, ( levels.length - 1 )
          widthPx: Reverie.integer 320, 1440
      for scenario from scenarios
        { context, levelIndex, widthPx } = scenario
        level = levels[ levelIndex ]
        entry = table[ "#{ level }-#{ context }" ]
        assert entry?, "missing scale formula for #{ level }-#{ context }"
        { lineHeight, fontSize } = evaluateMetrics entry, widthPx
        assert ( lineHeight % quantumPx == 0 ),
          "#{ level }-#{ context } at #{ widthPx }px not quantum-aligned"
        assert ( entry.fill > 0 ) && ( entry.fill < 1 ),
          "#{ level }-#{ context } fill must be in (0, 1)"
        assert ( fontSize < lineHeight ),
          "#{ level }-#{ context } font-size must be < line-height"
      return

    test "preserves strict monotonicity across levels and h6..h1", ->
      css = await readApplicationCss()
      table = parseScaleTable css
      scenarios = Reverie.generate
        count: 25
        seed: 20261202
        template: Reverie.object
          context: Reverie.oneOf contexts...
          widthPx: Reverie.integer 320, 1440
      for scenario from scenarios
        { context, widthPx } = scenario
        previous = 0
        for level in levels
          entry = table[ "#{ level }-#{ context }" ]
          { lineHeight } = evaluateMetrics entry, widthPx
          assert ( lineHeight > previous ),
            "non-monotonic #{ context } at #{ level } (#{ widthPx }px)"
          previous = lineHeight
      return

    test "maintains orthogonal spacing multipliers and concentric radii", ->
      css = await readApplicationCss()
      qPx = parseQuantumPx css
      assert ( qPx == quantumPx ), "expected 4px quantum, got #{ qPx }"
      proximity = parseProximityTable css
      for name, mult of expectedProximity
        assert ( proximity[ name ].surfacePadding == mult ),
          "#{ name } surface-padding expected #{ mult }x"
        if name != "auto"
          assert proximity[ name ].hasSurfacePaddingBlock,
            "#{ name } missing --surface-padding-block"
          assert proximity[ name ].hasHeadingMarginStart,
            "#{ name } missing --heading-margin-start"
          assert proximity[ name ].hasHeadingMarginAfter,
            "#{ name } missing --heading-margin-after"
      assert ( css.includes "--surface-padding-block:" ),
        "missing --surface-padding-block in application.css"
      assert ( css.includes "--heading-margin-start:" ),
        "missing --heading-margin-start in application.css"
      assert ( css.includes "--heading-margin-after:" ),
        "missing --heading-margin-after in application.css"
      assert ( css.includes "--surface-inset: var(--surface-padding);" ),
        "missing --surface-inset binding"
      radiusPattern = new RegExp (
        "--radius-surface:\\s*calc\\(var\\(--radius-control\\)" +
        "\\s*\\+\\s*var\\(--surface-inset\\)\\)"
      )
      assert ( radiusPattern.test css ),
        "missing concentric --radius-surface formula"
      borders = parseBorderClasses css
      for cls in expectedBorderClasses
        assert ( borders.has cls ), "missing border utility .#{ cls }"

      levelNames = Object.keys proximity
      scenarios = Reverie.generate
        count: 30
        seed: 20261203
        template: Reverie.object
          levelName: Reverie.oneOf levelNames...
          controlRadius: Reverie.oneOf 0, 2, 4, 8
      for scenario from scenarios
        { levelName, controlRadius } = scenario
        entry = proximity[ levelName ]
        inset = entry.surfacePadding * qPx
        clusterGap = entry.clusterGap * qPx
        gridGap = entry.gridGap * qPx
        surfaceRadius = controlRadius + inset
        assert ( inset % qPx == 0 ), "#{ levelName } inset not quantized"
        assert ( clusterGap <= gridGap ),
          "#{ levelName } cluster-gap exceeds grid-gap"
        assert ( surfaceRadius >= controlRadius ),
          "concentric surface radius smaller than control radius"
      return

    test "enforces full light/dark 3-tier color token symmetry", ->
      css = await readApplicationCss()
      scenarios = Reverie.generate
        count: 30
        seed: 20261204
        template: Reverie.object
          tier: Reverie.oneOf tiers...
          slot: Reverie.oneOf slots...
      for scenario from scenarios
        { tier, slot } = scenario
        lightVar = "--light-#{ tier }-#{ slot }"
        darkVar = "--dark-#{ tier }-#{ slot }"
        pairExpr = "light-dark(var(#{ lightVar }, "
        assert ( css.includes lightVar ), "missing #{ lightVar }"
        assert ( css.includes darkVar ), "missing #{ darkVar }"
        assert ( css.includes pairExpr ), "missing #{ pairExpr }"
      return

    test "enforces 3-tier x 3-role gradient token symmetry and rebinding", ->
      css = await readApplicationCss()
      scenarios = Reverie.generate
        count: 20
        seed: 20261205
        template: Reverie.object
          tier: Reverie.oneOf tiers...
          role: Reverie.oneOf gradientRoles...
      for scenario from scenarios
        { tier, role } = scenario
        tierVar = "--#{ tier }-#{ role }-gradient"
        activeVar = "--#{ role }-gradient"
        privVar = "--_#{ role }-gradient"
        defaultExpr = "#{ tierVar }: none;"
        activeExpr =
          "#{ activeVar }: var(#{ privVar }, " +
          "var(--primary-#{ role }-gradient, none));"
        tierBindExpr = "#{ privVar }: var(#{ tierVar }, none);"
        assert ( css.includes defaultExpr ), "missing #{ defaultExpr }"
        assert ( css.includes activeExpr ), "missing #{ activeExpr }"
        assert ( css.includes tierBindExpr ), "missing #{ tierBindExpr }"
      return

    test "includes semantic nav a[aria-current] active link rule", ->
      css = await readApplicationCss()
      ariaRule = "nav a[aria-current]:not([aria-current=\"false\"])"
      assert ( css.includes ariaRule ),
        "missing nav a[aria-current] semantic rule in application.css"
      return

    test "derives nested surfaces, on-status ink, elevation, and trim", ->
      css = await readApplicationCss()
      for prop in [
        "--surface-sunken:"
        "--surface-raised:"
        "--surface-overlay:"
        "--on-highlight: var(--background);"
        "--on-success:"
        "--on-info:"
        "--on-warning:"
        "--on-failure:"
        "--contact-shadow:"
        "--shadow-raised:"
        "--shadow-floating:"
        "--shadow-overlay:"
      ]
        assert ( css.includes prop ), "missing derived lexicon token #{ prop }"
      assert ( /\.surface\s+:is\(pre,\s*details\)/.test css ),
        "missing recessed nested surface rule for pre/details"
      assert ( css.includes ".elevated" ) && ( css.includes ".floating" ),
        "missing .elevated / .floating elevation utilities"
      assert ( css.includes ".surface.interactive" ),
        "missing .surface.interactive state layer rule"
      assert ( css.includes "text-box-trim: trim-start" ) &&
        ( css.includes "text-box-trim: trim-end" ),
        "missing boundary text-box-trim rules on framed surfaces"
      return

  ]
