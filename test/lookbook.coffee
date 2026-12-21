import assert from "@dashkite/assert"
import { test } from "@dashkite/amen"
import { once, pipe } from "@dashkite/joy/function"
import * as K from "@dashkite/katana"
import Mimic from "@dashkite/mimic"
import {
  themes
  createLookbookServer
  inspectDomSnapshot
  inspectSheetParsing
  inspectCascadeMatrix
  inspectStandaloneShadow
  inspectLayoutMatrix
  inspectFormsProbe
} from "./helpers/lookbook"

widths = [ 320, 1440 ]
layoutWidths = [ 280, 320, 768, 1440 ]

verifySnapshot = ({ snap, hoverBg, themeName, width }) ->
  label = "#{ themeName } @ #{ width }px"
  assert !snap.overflow,
    "#{ label }: overflow #{ snap.scrollWidth } > #{ snap.innerWidth }"
  assert ( snap.mainW > 100 ) && ( snap.asideW > 100 ),
    "#{ label }: collapsed container width"
  for i in [ 0...5 ]
    assert ( snap.hSizes[ i ] > snap.hSizes[ i + 1 ]),
      "#{ label }: heading sizes not descending [#{ snap.hSizes.join "," }]"
  assert ( snap.pLineHeight % 4 == 0 ),
    "#{ label }: p line-height #{ snap.pLineHeight } not quantum-aligned"
  assert ( snap.smallFontSize < snap.pFontSize ),
    "#{ label }: small must be smaller than p"
  assert ( snap.smallCopyVar.length > 0 ) && ( snap.smallFontVar.length > 0 ),
    "#{ label }: --small-copy-font-size / --small-font-size must resolve"
  assert ( snap.preCodeFontSize < snap.pFontSize ),
    "#{ label }: pre > code must be smaller than p"
  assert ( snap.hintFontSize < snap.pFontSize ) &&
    ( snap.errorFontSize < snap.pFontSize ),
    "#{ label }: hint and error must use smaller font-size than p"
  assert ( snap.smallestP < snap.smallP ) &&
    ( snap.smallP < snap.pFontSize ) &&
    ( snap.pFontSize < snap.largeP ) &&
    ( snap.largeP < snap.largestP ),
    "#{ label }: .smallest..largest copy scale must be ascending"
  assert ( snap.smallestH1 < snap.hSizes[ 0 ]) &&
    ( snap.hSizes[ 0 ] < snap.largestH1 ),
    "#{ label }: .smallest/.largest heading scale must bracket h1"
  assert ( snap.hdrSmaller < snap.hdrSmall ) &&
    ( snap.hdrSmall < snap.hdrBase ),
    "#{ label }: header.smaller < header.small < header"
  assert ( snap.artHeaderBg == snap.artPlainBg ) &&
    ( snap.artFooterBg == snap.artPlainBg ),
    "#{ label }: bare article with header/footer must stay plain"
  assert ( snap.artSurfaceBg != snap.artPlainBg ),
    "#{ label }: article.surface must receive card surface styling"
  assert ( snap.artNestedBg == snap.artPlainBg ),
    "#{ label }: outer article with nested footer must stay plain"
  assert ( snap.h2MarginTop > snap.postH2MarginTop ) &&
    ( snap.h2MarginTop % 4 == 0 ) &&
    ( snap.postH2MarginTop % 4 == 0 ),
    "#{ label }: asymmetric heading margins must be quantum multiples " +
    "(#{ snap.h2MarginTop } vs #{ snap.postH2MarginTop })"
  assert ( snap.inlineStrutHeight == snap.inlineStrutLineHeight ),
    "#{ label }: inline sub/sup/code/kbd expanded paragraph height " +
    "(#{ snap.inlineStrutHeight } vs #{ snap.inlineStrutLineHeight })"
  assert ( snap.asideH1 > snap.asideH2 ) &&
    ( snap.asideH2 > snap.asideH3 ) &&
    ( snap.asideH1 < snap.hSizes[ 0 ]) &&
    ( snap.asideP < snap.pFontSize ),
    "#{ label }: aside must compress all contexts coordinately"
  assert ( snap.smallH1 > snap.smallH2 ) &&
    ( snap.smallH2 > snap.smallH3 ) &&
    ( snap.smallH1 < snap.hSizes[ 0 ]),
    "#{ label }: .small must compress headings coordinately"
  assert ( snap.asideShadowInputFs < snap.shadowInputFs ),
    "#{ label }: aside coordinate compression must pierce Shadow DOM"
  for [ probeName, p ] in [
    [ "theme", snap.parity ]
    [ "0px", snap.borderNoneParity ]
    [ "3px", snap.borderThickParity ]
  ]
    assert (( Math.abs ( p.btn - p.input )) <= 0.5 ) &&
      (( Math.abs ( p.select - p.input )) <= 0.5 ) &&
      (( Math.abs ( p.ta - p.input )) <= 0.5 ),
      "#{ label } (#{ probeName }): control heights must match " +
      "(btn=#{ p.btn }, input=#{ p.input }, select=#{ p.select }, ta=#{ p.ta })"
  assert ( hoverBg != snap.baseBtnBg ),
    "#{ label }: .button :hover must change background"
  assert ( snap.disabledOpacity == "0.5" ) &&
    ( snap.disabledCursor == "not-allowed" ),
    "#{ label }: .button:disabled must apply opacity 0.5 and not-allowed"
  assert !( snap.inputFont.includes "monospace" ) &&
    !( snap.textareaFont.includes "monospace" ) &&
    !( snap.shadowInputFont.includes "monospace" ),
    "#{ label }: inputs must not force monospace font"
  assert ( snap.codeFont.includes "monospace" ) ||
    ( snap.codeFont.includes "Mono" ),
    "#{ label }: code must use monospace font"
  assert ( snap.bodyBg != snap.secBg ) && ( snap.bodyBg != snap.terBg ),
    "#{ label }: secondary and tertiary tiers must differ from primary"
  if ( themes[ themeName ].mode == "light" )
    assert ( snap.bodyBg != snap.darkBg ),
      "#{ label }: [data-mode='dark'] subtree must flip background"
  assert snap.hasGoodAutofill && !snap.hasBadAutofill,
    "#{ label }: autofill must use var(--background), never #000"
  assert ( snap.shadowSecBg == snap.secBg ),
    "#{ label }: Shadow DOM .secondary must match Light DOM"
  assert ( snap.shadowInputRadius == snap.inputRadius ),
    "#{ label }: Shadow DOM input must inherit Light DOM --radius-control"
  assert snap.hintOpen && ( snap.hintWidth > 0 ) && ( snap.hintHeight > 0 ),
    "#{ label }: Popover hint must open with visible dimensions"
  return

withTimeout = ( label, ms, promise ) ->
  timer = null
  timeout = new Promise ( _resolve, reject ) ->
    onTimeout = -> reject new Error "#{ label } timed out (#{ ms }ms)"
    timer = setTimeout onTimeout, ms
  try
    await Promise.race [ promise, timeout ]
  finally
    clearTimeout timer

gate = Promise.resolve()

runSerialized = ( fn ) ->
  next = gate.then fn, fn
  gate = next.catch -> undefined
  next

withPage = ({ start, width, label, run }) ->
  runSerialized ->
    pageErrors = []
    consoleErrors = []
    stack = null
    setup = pipe [
      start
      Mimic.context
      Mimic.page
      Mimic.viewport width: width, height: 900
      K.peek ( page ) ->
        page.on "pageerror", ( err ) ->
          pageErrors.push ( err?.message ? String err )
        page.on "console", ( msg ) ->
          if msg.type() == "error"
            consoleErrors.push msg.text()
        await page.bringToFront()
        return
    ]
    try
      stack = await withTimeout "#{ label } setup", 20000, setup()
      result = await withTimeout "#{ label } run", 20000, ( run stack )
    finally
      if stack?
        [ _browser, context ] = stack
        await withTimeout "#{ label } context.close", 10000, context.close()
    assert ( pageErrors.length == 0 ), "pageErrors: #{ pageErrors.join "; " }"
    assert ( consoleErrors.length == 0 ),
      "consoleErrors: #{ consoleErrors.join "; " }"
    result

runLookbookPage = ({ start, baseUrl, themeName, width }) ->
  snap = null
  hoverBg = null
  label = "#{ themeName }@#{ width }"
  await withPage {
    start
    width
    label
    run: ( stack ) ->
      step = "init"
      coords = null
      mark = ( s ) -> K.peek -> step = s ; return
      flow = pipe [
        mark "goto"
        Mimic.goto "#{ baseUrl }/page/#{ themeName }"
        mark "waitReady"
        Mimic.waitFor ( -> window.__lookbookReady == true ), timeout: 4000
        mark "inspect"
        Mimic.evaluate inspectDomSnapshot
        K.peek ( data ) -> snap = data
        K.drop
        mark "select"
        Mimic.evaluate ->
          btn = document.querySelector "#btn-link"
          btn.scrollIntoView block: "center", behavior: "instant"
          r = btn.getBoundingClientRect()
          x: r.left + r.width / 2
          y: r.top + r.height / 2
        K.peek ( pt ) -> coords = pt
        K.drop
        mark "hover"
        K.peek ( page ) ->
          await page.mouse.move coords.x, coords.y
          return
        mark "waitHover"
        Mimic.waitFor ( ->
          el = document.querySelector "#btn-link"
          ( getComputedStyle el ).backgroundColor != window.__baseBtnBg
        ), timeout: 2000
        mark "readHover"
        Mimic.evaluate ->
          ( getComputedStyle ( document.querySelector "#btn-link" ))
            .backgroundColor
        K.peek ( bg ) -> hoverBg = bg
        K.drop
      ]
      try
        await withTimeout "#{ label } run", 8000, ( flow stack )
      catch err
        msg = "#{ label } failed at step [#{ step }]: #{ err.message }"
        throw new Error msg
  }
  verifySnapshot { snap, hoverBg, themeName, width }

runSheetParsingAudit = ( start, baseUrl ) ->
  report = null
  await withPage {
    start
    width: 1280
    label: "sheet-audit"
    run: ( stack ) ->
      flow = pipe [
        Mimic.goto "#{ baseUrl }/probe-cascade"
        Mimic.waitFor ( -> window.__cascadeReady == true ), timeout: 10000
        Mimic.evaluate inspectSheetParsing
        K.peek ( data ) -> report = data
        K.drop
      ]
      await flow stack
  }
  for [ name, info ] in ( Object.entries report )
    assert !info.error?,
      "CSSStyleSheet.replaceSync failed on #{ name }: #{ info.error }"
    assert ( info.rulesCount > 0 ),
      "#{ name } parsed 0 CSS rules (top=#{ info.topCount }, " +
      "first=#{ info.firstType }, len=#{ info.txtLen })"
    assert ( info.emptyRules.length == 0 ),
      "#{ name } dropped declarations in: #{ info.emptyRules.join ", " }"
  return

runCascadeProbe = ( start, baseUrl ) ->
  data = null
  standalone = null
  await withPage {
    start
    width: 1280
    label: "cascade-probe"
    run: ( stack ) ->
      flow = pipe [
        Mimic.goto "#{ baseUrl }/probe-cascade"
        Mimic.waitFor ( -> window.__cascadeReady == true ), timeout: 10000
        Mimic.evaluate inspectCascadeMatrix
        K.peek ( res ) -> data = res
        K.drop
        Mimic.goto "#{ baseUrl }/probe-standalone"
        Mimic.waitFor ( -> window.__standaloneReady == true ), timeout: 10000
        Mimic.evaluate inspectStandaloneShadow
        K.peek ( res ) -> standalone = res
        K.drop
      ]
      await flow stack
  }

  assert ( data.unlayeredColor == "rgb(255, 0, 128)" ),
    "unlayered CSS must override @layer utilities"
  assert ( data.semanticBtnColor == data.utilErrorColor ),
    ".error utility must override @layer semantic button color"

  { tiers, modes, shadows } = data
  assert ( tiers.secInPrim.bg != tiers.prim.bg ) &&
    ( tiers.secInPrim.subtle != tiers.prim.subtle ) &&
    ( tiers.secInPrim.border != tiers.prim.border ),
    "nested .secondary must recompute surface and border tokens"
  assert ( tiers.terInSec.bg != tiers.secInPrim.bg ) &&
    ( tiers.primInSec.bg == tiers.prim.bg ),
    "nested .tertiary and inner .primary must resolve cleanly"

  assert ( modes.darkInLight.bg != modes.light.bg ) &&
    ( modes.lightInDarkPrim.bg == modes.light.bg ) &&
    ( modes.lightInDark.bg == tiers.secInPrim.bg ) &&
    ( modes.secInDark.bg != modes.darkInLight.bg ),
    "nested [data-mode] and .secondary must preserve mode + tier"
  assert ( modes.darkInSec.bg == modes.secInDark.bg ) &&
    ( modes.darkInSec.subtle == modes.secInDark.subtle ),
    "[data-mode='dark'] inside .secondary must keep secondary tier"

  assert ( shadows.inDark.host.bg == modes.darkInLight.bg ),
    "Shadow host inside [data-mode='dark'] must inherit dark mode"
  assert ( shadows.inSec.host.bg == tiers.secInPrim.bg ) &&
    ( shadows.inSec.host.subtle == tiers.secInPrim.subtle ) &&
    ( shadows.inSec.host.focusRing == tiers.secInPrim.focusRing ),
    "Shadow host inside .secondary must inherit secondary tier"
  assert ( shadows.attrSec.host.bg == tiers.secInPrim.bg ) &&
    ( shadows.attrDark.host.bg == modes.darkInLight.bg ),
    "Shadow host attributes .secondary / [data-mode='dark'] must apply"
  assert ( shadows.allBoxColor == data.utilErrorColor ) &&
    ( shadows.orderErrColor == data.utilErrorColor ),
    "verve.all and [utilities, forms] order must preserve @layer utilities"
  assert ( shadows.compactGapA == shadows.clusterGap ) &&
    ( shadows.compactGapB == shadows.clusterGap ) &&
    ( shadows.clusterGap != shadows.formGap ),
    "compact form gap must beat forms regardless of adoption order"

  { gradients } = data
  assert ( gradients.backdropImg.includes "linear-gradient" ),
    "backdrop container must layer --backdrop-gradient"
  assert ( gradients.backdropRepeat == "no-repeat" ),
    "backdrop container must use background-repeat: no-repeat"
  assert ( gradients.ctaBg != gradients.neutralBg ),
    "elevated CTA button must use filled --highlight, not --background"
  assert ( gradients.ctaFg == tiers.prim.bg ),
    "elevated CTA button text must use --background"
  assert ( gradients.ctaImg.includes "linear-gradient" ),
    "elevated CTA button must layer --interactive-gradient"
  assert ( gradients.neutralImg.includes "linear-gradient" ),
    "neutral button must layer --surface-gradient"
  assert ( gradients.cardImg.includes "linear-gradient" ),
    "card article must layer --surface-gradient"
  assert ( gradients.secBtnImg.includes "linear-gradient" ) &&
    ( gradients.secBtnImg != gradients.neutralImg ),
    ".secondary must rebind --surface-gradient to secondary tier"
  assert ( shadows.compactSubmitBg == gradients.ctaBg ),
    "compact.styl must not clobber elevated submit button background"

  { navAria, polish } = data
  assert ( navAria.currentBg != navAria.plainBg ) &&
    ( navAria.currentWeight == "600" ) &&
    ( navAria.falseBg == navAria.plainBg ),
    "nav a[aria-current] must highlight active link " +
    "and ignore aria-current=false"

  assert ( polish.sunkenPreBg != polish.surfBg ),
    "nested pre inside .surface must recess via --surface-sunken"
  assert ( polish.borderlessShadow != "none" ),
    ".surface.border-none must retain --contact-shadow boundary"
  assert ( polish.elevatedShadow != "none" ) &&
    ( polish.elevatedShadow != polish.borderlessShadow ),
    ".surface.elevated must resolve --shadow-raised above contact ring"
  assert ( polish.btnForcedHoverBg != polish.btnRestBg ) &&
    ( polish.ctaForcedHoverBg != polish.ctaRestBg ) &&
    ( polish.ctaForcedHoverFg == polish.ctaRestFg ),
    "[data-force-state='hover'] must shift button surface without mutating fg"
  assert ( polish.leadPadStart < polish.plainPadStart ) &&
    ( polish.leadPadEnd == polish.plainPadEnd ) &&
    (( polish.plainPadStart - polish.leadPadStart ) == 4 ),
    "leading-icon button must shift start padding inward by 1 quantum (4px)"
  assert (( Math.abs ( polish.iconOnlyW - polish.iconOnlyH )) <= 0.5 ),
    "icon-only button must resolve to square quantum touch target"

  assert ( standalone.fg.length > 0 ) && ( standalone.bg.length > 0 ) &&
    ( standalone.subtle.length > 0 ) && ( standalone.focusRing.length > 0 ),
    "standalone Shadow DOM :host must resolve colors without Light DOM CSS"
  assert ( standalone.inputBg.length > 0 ) &&
    ( standalone.inputRadius == "4px" ) &&
    ( standalone.inputRadius != "0px" ),
    "standalone Shadow DOM form input must resolve 4px radius and bg"
  assert ( parseFloat standalone.inputBorderTopWidth ) >= 1,
    "standalone Shadow DOM input borderTopWidth must be >= 1px"
  assert ( parseFloat standalone.inputPaddingBlock ) >= 4,
    "standalone Shadow DOM input paddingBlock must be >= 4px"
  assert ( parseFloat standalone.inputFontSize ) >= 14,
    "standalone Shadow DOM input fontSize must be >= 14px"
  assert ( standalone.darkBg != standalone.lightBg ),
    "standalone Shadow DOM [data-mode] must switch dark and light bg"
  return

runLayoutProbe = ( start, baseUrl, width ) ->
  snap = null
  await withPage {
    start
    width
    label: "layout-#{ width }"
    run: ( stack ) ->
      flow = pipe [
        Mimic.goto "#{ baseUrl }/probe-layout"
        Mimic.evaluate inspectLayoutMatrix
        K.peek ( res ) -> snap = res
        K.drop
      ]
      await flow stack
  }

  assert !snap.overflow,
    "#{ width }px layout overflow: #{ snap.scrollWidth } > #{ snap.innerWidth }"
  for [ id, rect ] in ( Object.entries snap.rects )
    assert ( rect.w >= 10 ),
      "#{ width }px: ##{ id } collapsed to #{ rect.w }px"
  for id in [ "main-root", "grid-sec", "grid-art", "grid-aside", "sb-aside" ]
    assert ( snap.rects[ id ].containerType == "normal" ),
      "#{ width }px: ##{ id } must have default container-type: normal"
  assert ( snap.narrowContainerType == "inline-size" ),
    "#{ width }px: #narrow-container (.container) must have " +
    "container-type: inline-size"
  if width == 1440
    assert ( snap.containerPFs < snap.viewportPFs ),
      "1440px: narrow .container p (#{ snap.containerPFs }) must be " +
      "smaller than viewport p (#{ snap.viewportPFs })"
    assert ( snap.rects[ "sb-aside" ].top == snap.rects[ "sb-section" ].top ),
      "1440px: .sidebar must place aside and section side by side"
    assert ( Math.abs ( snap.narrowTableW - snap.narrowTheadW )) <= 1,
      "1440px: #narrow-table thead must span full table width"
  if width <= 320
    assert ( snap.wideFigureScrollW > snap.wideFigureClientW ),
      "#{ width }px: #wide-table-wrap figure must scroll horizontally"
  for i in [ 0...5 ]
    assert ( snap.headings[ i ].fs > snap.headings[ i + 1 ].fs ),
      "#{ width }px: headings not strictly descending"
  for h in snap.headings
    assert ( h.lh % 4 == 0 ),
      "#{ width }px: heading line-height #{ h.lh } not quantum-aligned"
  return

runFormsProbe = ( start, baseUrl ) ->
  data = null
  await withPage {
    start
    width: 1024
    label: "forms-probe"
    run: ( stack ) ->
      flow = pipe [
        Mimic.goto "#{ baseUrl }/probe-forms"
        Mimic.waitFor ( -> window.__formsReady == true ), timeout: 10000
        Mimic.evaluate inspectFormsProbe
        K.peek ( res ) -> data = res
        K.drop
      ]
      await flow stack
  }

  for entry in data.inputFonts
    assert !( entry.fontFamily.toLowerCase().includes "monospace" ),
      "#{ entry.id } inherited monospace font: #{ entry.fontFamily }"
  for i in [ 0...( data.taHeights.length - 1 )]
    assert ( data.taHeights[ i ].h < data.taHeights[ i + 1 ].h ),
      "textarea heights not ascending at index #{ i }"
  assert ( data.lhRadio.appearance == "none" ) &&
    ( data.lhRadio.w > 0 ) && ( data.lhRadio.h > 0 ),
    "Light DOM radio must render with non-zero dimensions"
  assert ( data.lhCb.appearance == "none" ) &&
    ( data.lhCb.w > 0 ) && ( data.lhCb.h > 0 ),
    "Light DOM checkbox must render with non-zero dimensions"
  assert ( data.reqCbBorder == data.accentColor ) &&
    ( data.reqRadioBorder == data.accentColor ),
    "required checkbox/radio must keep accent border, not warning"

  assert ( data.afterDivDisplay == "block" ) &&
    ( data.afterPFontSize == data.pFontSize ),
    "Light DOM form ~ div:last-child must not inherit field admonition"
  assert ( data.arborCtrlDisplay == "block" ),
    "div.field-control with label+input must not be forced into flex row"
  assert ( data.ftrRadiosFlexDir == "column" ) &&
    ( data.ftrRadiosFontSize == data.pFontSize ),
    ".field ending with radio div must not get admonition row styles"

  assert ( Math.abs ( data.wideFormMainLeft - data.wideFormLeft )) <= 1,
    "form > main must be flush left (#{ data.wideFormMainLeft } vs " +
    "#{ data.wideFormLeft })"
  assert ( data.wideFormMainMarginLeft == "0px" ) &&
    ( data.wideFormMainPaddingLeft == "0px" ),
    "form > main must not inherit body > main margin/padding"
  assert ( data.wideSingleColWidth <= 385 ),
    "single non-prose form field must cap at <= 24rem " +
    "(got #{ data.wideSingleColWidth }px)"
  assert ( data.vfMainPaddingLeft == "0px" ) &&
    ( data.vfMainMarginLeft == "0px" ),
    "Shadow DOM <main class='field'> must have 0px left padding/margin"
  assert ( data.wideBtnWidth >= 127 ),
    "standard form button must honor min-inline-size: 8rem " +
    "(got #{ data.wideBtnWidth }px)"
  assert ( data.vfHintBtnWidth < 127 ),
    "popover hint button must keep min-inline-size: unset"
  assert ( data.vfScaledErrFs == 19 ),
    "Shadow DOM :host must re-evaluate --small-font-size alias " +
    "(expected 19px, got #{ data.vfScaledErrFs }px)"
  assert ( data.compactBtnWidth <= 97 ) &&
    ( data.compactBtnMinInlineSize == "96px" ),
    "compact form button must honor 6rem " +
    "(got #{ data.compactBtnWidth }px, min=#{ data.compactBtnMinInlineSize })"
  assert ( data.asideLhErrFs < data.lhErrFs ) &&
    ( data.asideLhErrLh < data.lhErrLh ),
    "Light DOM .field admonition inside aside must shift font-size " +
    "and line-height"
  assert ( data.asideLhRadioPFs < data.lhRadioPFs ) &&
    ( data.asideLhRadioPLh < data.lhRadioPLh ),
    "Light DOM radio helper p inside aside must shift font-size " +
    "and line-height"
  assert ( data.asideLhHintBtnFs < data.lhHintBtnFs ),
    "Light DOM popovertarget button inside aside must shift font-size"

  for [ label, sf ] in [[ "auto", data.vfAuto ], [ "hint", data.vfHint ]]
    assert sf.isOpen && ( sf.hintW > 0 ) && ( sf.hintH > 0 ),
      "Shadow DOM popover=#{ label } failed to open"
    assert ( sf.hintFs < data.pFontSize ) && ( sf.errFs < data.pFontSize ),
      "Shadow DOM #{ label } hint/error must be smaller than copy"
    assert !( sf.inputFont.toLowerCase().includes "monospace" ) &&
      !( sf.taFont.toLowerCase().includes "monospace" ),
      "Shadow DOM #{ label } input/textarea must not be monospace"
    assert ( sf.radioAppearance == "none" ) &&
      ( sf.radioW > 0 ) && ( sf.radioH > 0 ),
      "Shadow DOM #{ label } radio must render with non-zero dimensions"

  dc = data.disabledControls
  for key in [
    "cbLabel", "cbStandalone", "radioLabel", "radioStandalone"
    "range", "color", "fileLabel", "fileStandalone"
  ]
    assert ( dc[ key ].opacity == "0.5" ) &&
      ( dc[ key ].cursor == "not-allowed" ),
      "disabled #{ key } must apply opacity 0.5 and cursor not-allowed " +
      "(got opacity=#{ dc[ key ].opacity }, cursor=#{ dc[ key ].cursor })"
  for key in [ "cbInner", "radioInner" ]
    assert ( dc[ key ].opacity == "1" ) &&
      ( dc[ key ].cursor == "not-allowed" ),
      "wrapped disabled #{ key } must avoid double-dimming " +
      "(got opacity=#{ dc[ key ].opacity }, cursor=#{ dc[ key ].cursor })"
  for [ name, link ] in ( Object.entries data.disabledLinks )
    assert ( link.opacity == "0.5" ) &&
      ( link.cursor == "not-allowed" ) &&
      ( link.pointerEvents == "none" ),
      "disabled link #{ name } must apply opacity 0.5, not-allowed, " +
      "and pointer-events: none (got #{ JSON.stringify link })"
  return

export default ->
  server = null
  baseUrl = null
  browserLaunched = false
  sharedBrowser = once Mimic.browser
  start = ->
    browserLaunched = true
    [ browser ] = await sharedBrowser()
    [ browser ]

  lookbookCases =
    for themeName of themes
      for width in widths
        do ( themeName, width ) ->
          test "renders #{ themeName } at #{ width }px", ->
            await runLookbookPage { start, baseUrl, themeName, width }

  layoutCases =
    for width in layoutWidths
      do ( width ) ->
        test "layout and container integrity at #{ width }px", ->
          await runLayoutProbe start, baseUrl, width

  tests = [
    lookbookCases.flat()...
    test "audits CSSStyleSheet.replaceSync() across all exported sheets", ->
      await runSheetParsingAudit start, baseUrl
    test "enforces cascade layers, tier nesting, modes, and Shadow DOM", ->
      await runCascadeProbe start, baseUrl
    layoutCases...
    test "verifies Vellum form-field Shadow DOM and Light DOM isolation", ->
      await runFormsProbe start, baseUrl
  ]

  group = test "Chromium 4-Archetype Lookbook", tests
  group
    .before ->
      { server, baseUrl } = await createLookbookServer()
      return
    .after ->
      server?.close()
      if browserLaunched
        [ browser ] = await sharedBrowser()
        await withTimeout "browser.close", 10000, browser.close()
      return
