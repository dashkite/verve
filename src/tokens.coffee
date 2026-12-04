SpacingMultipliers =
  coziest: 1
  cozier: 2
  cozy: 3
  auto: 4
  roomy: 5
  roomier: 6
  roomiest: 8

ConcentricSurface =
  "calc(var(--radius-control) + var(--surface-inset))"

CornerProfiles =
  none:
    control: "0px"
    interactive: "0px"
    surface: "0px"
  smallest:
    control: "2px"
    interactive: "2px"
    surface: ConcentricSurface
  smaller:
    control: "4px"
    interactive: "0.5rem"
    surface: ConcentricSurface
  small:
    control: "0.5rem"
    interactive: "0.5rem"
    surface: ConcentricSurface
  round:
    control: "0.75rem"
    interactive: "1rem"
    surface: ConcentricSurface
  rounder:
    control: "1rem"
    interactive: "1.5rem"
    surface: ConcentricSurface
  pill:
    control: "0.5rem"
    interactive: "calc(infinity * 1px)"
    surface:
      "clamp(0.75rem, calc(var(--radius-control) + var(--surface-inset)), " +
        "1.25rem)"

BorderWidths =
  none: "0px"
  hairline: "1px"
  thin: "1.5px"
  medium: "2px"
  thick: "3px"

lookupOption = ( table, key, fallbackKey ) ->
  if ( typeof key == "string" ) && ( Object.hasOwn table, key )
    table[ key ]
  else
    table[ fallbackKey ]

buildProximityTokens = ( spacing = "auto" ) ->
  m = lookupOption SpacingMultipliers, spacing, "auto"
  spaceUnit =
    if m == 4
      "min(var(--quantum), 2lvw)"
    else
      "min(calc(#{ m / 4 } * var(--quantum)), #{ m / 2 }lvw)"
  {
    "--space-unit": spaceUnit
    "--copy-margin": "calc(#{ m } * var(--quantum))"
    "--cluster-gap": "calc(#{ Math.max 1, ( m - 1 )} * var(--quantum))"
    "--grid-gap": "calc(#{ m } * var(--quantum))"
    "--surface-padding": "calc(#{ m } * var(--quantum))"
    "--surface-inset": "var(--surface-padding)"
    "--gap": "var(--grid-gap)"
    "--padding": "var(--surface-padding)"
  }

buildShapeTokens = ( corners = "smaller", borders = "hairline" ) ->
  profile = lookupOption CornerProfiles, corners, "smaller"
  borderWidth = lookupOption BorderWidths, borders, "hairline"
  {
    "--radius-control": profile.control
    "--radius-interactive": profile.interactive
    "--radius-surface": profile.surface
    "--border-width": borderWidth
  }

formatThemeCss = ( tokenGroups = []) ->
  lines = []
  seenQuantum = false
  for group in ( tokenGroups ? [])
    if ( group? ) && ( typeof group == "object" )
      for [ name, value ] in ( Object.entries group ) when value?
        if name == "--quantum"
          continue if seenQuantum
          seenQuantum = true
        lines.push "  #{ name }: #{ value };"
  ":root, :host {\n#{ lines.join "\n" }\n}\n"

export {
  BorderWidths
  CornerProfiles
  SpacingMultipliers
  buildProximityTokens
  buildShapeTokens
  formatThemeCss
}

export default {
  BorderWidths
  CornerProfiles
  SpacingMultipliers
  buildProximityTokens
  buildShapeTokens
  formatThemeCss
}
