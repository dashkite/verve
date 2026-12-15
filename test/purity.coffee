import fs from "node:fs/promises"
import path from "node:path"
import assert from "@dashkite/assert"
import { test } from "@dashkite/amen"
import { isString } from "@dashkite/joy/type"

srcRoot = path.resolve "build/browser/src"

collectJavaScriptFiles = ( directory ) ->
  entries = await fs.readdir directory, withFileTypes: true
  files = []
  for entry from entries
    fullPath = path.join directory, entry.name
    if entry.isDirectory()
      nested = await collectJavaScriptFiles fullPath
      files.push nested...
    else if entry.isFile() && ( entry.name.endsWith ".js" )
      files.push fullPath
  files

fileExists = ( target ) ->
  try
    stat = await fs.stat target
    stat.isFile()
  catch
    false

resolveImportTarget = ( filePath, specifier ) ->
  base = path.resolve ( path.dirname filePath ), specifier
  if await fileExists base
    true
  else if await fileExists "#{ base }.js"
    true
  else if await fileExists ( path.join base, "index.js" )
    true
  else
    false

stripComments = ( source ) ->
  source
    .replace /\/\*[\s\S]*?\*\//g, ""
    .replace /^\s*\/\/.*$/gm, ""

checkFilePurity = ( filePath ) ->
  raw = await fs.readFile filePath, "utf8"
  content = stripComments raw
  rel = path.relative srcRoot, filePath
  assert !( /(?:from|import)\s*["']node:/.test content ),
    "#{ rel } must not import node:* built-ins"
  assert !( /\bBuffer\b/.test content ),
    "#{ rel } must not reference Node Buffer"
  assert !( /\brequire\s*\(/.test content ),
    "#{ rel } must not call CommonJS require()"
  assert !( /\bmodule\.exports\b/.test content ),
    "#{ rel } must not assign module.exports"
  importPattern = new RegExp (
    "(?:import|export)\\s+(?:[^\"']*?\\s+from\\s+)?[\"'](\\.[^\"']+)[\"']"
  ), "g"
  for match from content.matchAll importPattern
    specifier = match[ 1 ]
    exists = await resolveImportTarget filePath, specifier
    assert exists, "#{ rel } has dangling relative import #{ specifier }"
  return

export default ->
  test "Browser Artifact Purity", [

    test "compiled browser JS has zero Node leaks or dangling imports", ->
      files = await collectJavaScriptFiles srcRoot
      assert ( files.length > 0 ), "expected compiled JS in build/browser/src"
      for filePath from files
        await checkFilePurity filePath
      return

    test "Atlas resolves @dashkite/verve browser ESM import map cleanly", ->
      response = await fetch "#{ process.env.ATLAS_URL }/import-map.json"
      assert.equal response.status, 200
      importMap = await response.json()
      entryUrl = importMap.imports?[ "@dashkite/verve" ]
      assert ( isString entryUrl ),
        "expected @dashkite/verve in generated import map"
      entryResponse = await fetch entryUrl
      assert.equal entryResponse.status, 200
      return

  ]
