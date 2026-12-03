import { test } from "@dashkite/amen"
import print from "@dashkite/amen-console"

import invariants from "./invariants"
import lookbook from "./lookbook"
import purity from "./purity"
import tokens from "./tokens"

do ->
  await print test "Verve", [
    tokens()
    invariants()
    purity()
    lookbook()
  ]
