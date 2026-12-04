import animations from "./animations"
import colors from "./colors"
import compact from "./compact"
import component from "./component"
import forms from "./forms"
import Lexicon from "./lexicon"
import reset from "./reset"
import Semantic from "./semantic"
import {
  BorderWidths
  CornerProfiles
  SpacingMultipliers
  buildProximityTokens
  buildShapeTokens
  formatThemeCss
} from "./tokens"
import typography from "./typography"
import Utilities from "./utilities"

{ icons } = Utilities

color = colors

utilitySheets = [
  Utilities.admonitions
  Utilities.alignment
  Utilities.borders
  Utilities.colors
  Utilities.justification
  Utilities.navigation
  Utilities.orientation
  Utilities.proximity
  Utilities.size
  Utilities.typography
  Utilities.Types.icon
  Utilities.Types.layout
]

utilities = utilitySheets.join "\n"

all = [
  reset
  Lexicon.borders
  Lexicon.colors
  Lexicon.proximity
  Lexicon.typography
  Semantic.colors
  Semantic.layout
  Semantic.navigation
  Semantic.typography
  forms
  utilities
  animations
]

application = all.join "\n"

export {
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
}

export default {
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
}
