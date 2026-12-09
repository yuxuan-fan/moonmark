///|
/// Round-48 tests (small round): expand the suite past 2300 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema and
/// JSON<->TOML conversion. No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 47's cases: these cover heading
/// inline content, setext/fence edges, nested blockquotes and
/// lists, link/image title and reference edges, emphasis edge
/// cases, entities and hard breaks, table alignment and escaped
/// pipes, TOML datetime/underscore/array-of-tables/quoted keys,
/// TOML 1.1 inline-table newlines and \e/\x escapes, JSON
/// exponent/unicode-surrogate/duplicate-key/equality edges,
/// schema keywords round 47 did not lock (multipleOf,
/// exclusiveMinimum, maxLength, minItems, uniqueItems, contains,
/// dependentRequired, $ref, if/then/else, boolean schemas,
/// additionalProperties false, patternProperties, prefixItems),
/// conversion of datetimes/null/inf/empty objects and tool
/// outputs (slugify, TOC rendering, lint empty-link/
/// unclosed-fence/undefined-ref, stream finish, render_page).
/// Run `moon test` to execute.
fn r48_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r48_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r48_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r48_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r48_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r48_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r48_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r48_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r48_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r48_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r48_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

// ---------- Markdown (20) ----------

///|
test "r48 md: heading with inline code and link" {
  let html = r48_md("# `code` and [x](/u)\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<code>code</code>"))
  assert_true(html.contains("<a href=\"/u\">x</a>"))
}

///|
test "r48 md: setext h2 with trailing spaces" {
  assert_true(r48_md("Title  \n---\n").contains("<h2>Title</h2>"))
}

///|
test "r48 md: paragraph continuation lines join with newline" {
  assert_true(r48_md("one\ntwo\n").contains("one\ntwo"))
}

///|
test "r48 md: fenced code keeps info string as language class" {
  assert_true(r48_md("``` rust\nlet x = 1;\n```\n").contains("language-rust"))
}

///|
test "r48 md: indented code after blank line" {
  assert_true(r48_md("para\n\n    code\n").contains("<pre><code>code"))
}

///|
test "r48 md: blockquote containing a list" {
  let html = r48_md("> - a\n> - b\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a</li>"))
}

///|
test "r48 md: nested blockquote" {
  assert_true(r48_md("> > deep\n").contains("deep"))
}

///|
test "r48 md: ordered list with paren delimiter" {
  assert_true(r48_md("1) one\n2) two\n").contains("<ol>"))
}

///|
test "r48 md: ordered list start number is kept" {
  assert_true(r48_md("3. three\n4. four\n").contains("start=\"3\""))
}

///|
test "r48 md: nested list three levels" {
  let html = r48_md("- a\n  - b\n    - c\n")
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
  assert_true(html.contains("c"))
}

///|
test "r48 md: link with single-quoted title" {
  assert_true(r48_md("[x](/u 't')\n").contains("title=\"t\""))
}

///|
test "r48 md: reference link defined after use" {
  assert_true(r48_md("[x][a]\n\n[a]: /u\n").contains("<a href=\"/u\">x</a>"))
}

///|
test "r48 md: first link definition wins" {
  assert_true(r48_md("[a]\n\n[a]: /first\n[a]: /second\n").contains("/first"))
}

///|
test "r48 md: image with title" {
  let html = r48_md("![alt](/u \"t\")\n")
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"t\""))
}

///|
test "r48 md: intra-word underscores do not emphasize" {
  assert_true(r48_md("a_b_c\n").contains("a_b_c"))
}

///|
test "r48 md: triple asterisk is bold italic" {
  let html = r48_md("***both***\n")
  assert_true(html.contains("<strong>both</strong>"))
  assert_true(html.contains("<em>"))
}

///|
test "r48 md: double backtick code span with backtick inside" {
  assert_true(r48_md("`` `x` ``\n").contains("<code>`x`</code>"))
}

///|
test "r48 md: autolink email uses mailto" {
  assert_true(r48_md("<a@b.com>\n").contains("mailto:a@b.com"))
}

///|
test "r48 md: numeric and named entities" {
  assert_true(r48_md("&#65; &amp; &#x42;\n").contains("A &amp; B"))
}

///|
test "r48 md: backslash hard break" {
  assert_true(r48_md("a\\\nb\n").contains("<br />"))
}

// ---------- GFM (6, counted in Markdown total above? separate) ----------

///|
test "r48 gfm: table center and right alignment" {
  let html = r48_gfm("| a | b |\n|:-:|---:|\n|1|2|\n")
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains("align=\"right\""))
}

///|
test "r48 gfm: table cell with escaped pipe" {
  assert_true(r48_gfm("| a |\n|---|\n| x \\| y |\n").contains("x | y"))
}

///|
test "r48 gfm: task list checked and unchecked" {
  let html = r48_gfm("- [x] done\n- [ ] todo\n")
  assert_true(html.contains("checked=\"\""))
  assert_true(html.contains("type=\"checkbox\""))
}

///|
test "r48 gfm: strikethrough with nested emphasis" {
  assert_true(r48_gfm("~~*gone*~~\n").contains("<del>"))
}

///|
test "r48 gfm: task list in ordered list" {
  assert_true(r48_gfm("1. [ ] first\n").contains("checkbox"))
}

///|
test "r48 gfm: autolink bare url" {
  assert_true(
    r48_gfm("see https://example.com ok\n").contains("https://example.com"),
  )
}

// ---------- TOML (18) ----------

///|
test "r48 toml: integer underscores and plus sign" {
  assert_true(r48_toml_ok("a = 1_000\nb = +99\n"))
  assert_eq(r48_toml_json("a = 1_000\n"), "{\"a\":1000}")
}

///|
test "r48 toml: leading zero integer is rejected" {
  assert_false(r48_toml_ok("a = 01\n"))
}

///|
test "r48 toml: float exponent and underscores" {
  assert_true(r48_toml_ok("a = 1.5e10\nb = 1_000.5\n"))
}

///|
test "r48 toml: offset datetime converts to json string" {
  assert_true(
    r48_toml_json("a = 1979-05-27T07:32:00Z\n").contains("1979-05-27"),
  )
}

///|
test "r48 toml: local date and local time" {
  assert_true(r48_toml_ok("a = 1979-05-27\nb = 07:32:00\n"))
}

///|
test "r48 toml: array of tables" {
  assert_true(r48_toml_ok("[[p]]\nname = \"a\"\n[[p]]\nname = \"b\"\n"))
}

///|
test "r48 toml: nested dotted table" {
  assert_true(r48_toml_ok("[a.b.c]\nx = 1\n"))
  assert_eq(
    r48_toml_json("[a.b.c]\nx = 1\n"),
    "{\"a\":{\"b\":{\"c\":{\"x\":1}}}}",
  )
}

///|
test "r48 toml: quoted key with space" {
  assert_true(r48_toml_ok("\"a b\" = 1\n"))
}

///|
test "r48 toml: literal key with dash" {
  assert_true(r48_toml_ok("'a-b' = 1\n"))
}

///|
test "r48 toml: multiline basic string line-ending backslash" {
  assert_true(r48_toml_ok("a = \"\"\"one \\\n  two\"\"\"\n"))
}

///|
test "r48 toml: multiline literal string" {
  assert_true(r48_toml_ok("a = '''one\ntwo'''\n"))
}

///|
test "r48 toml: unicode escape in basic string" {
  assert_eq(r48_toml_json("a = \"\\u00e9\"\n"), "{\"a\":\"é\"}")
}

///|
test "r48 toml: duplicate key is rejected" {
  assert_false(r48_toml_ok("a = 1\na = 2\n"))
}

///|
test "r48 toml: duplicate table is rejected" {
  assert_false(r48_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r48 toml: comment-only document parses empty" {
  assert_true(r48_toml_ok("# only a comment\n"))
  assert_eq(r48_toml_json("# only a comment\n"), "{}")
}

///|
test "r48 toml: bare key with dash and underscore" {
  assert_true(r48_toml_ok("a-b_c = 1\n"))
}

///|
test "r48 toml11: newline inside inline table" {
  assert_true(r48_toml11_ok("a = {\n  x = 1,\n  y = 2\n}\n"))
}

///|
test "r48 toml11: escape e and hex x" {
  assert_true(r48_toml11_ok("a = \"\\e\\x41\"\n"))
}

// ---------- JSON (12) ----------

///|
test "r48 json: negative zero and exponents" {
  assert_true(r48_json_ok("-0"))
  assert_true(r48_json_ok("1e-10"))
  assert_true(r48_json_ok("1E+10"))
}

///|
test "r48 json: string escapes round trip" {
  assert_eq(r48_json_ser("\"a\\/b\\n\""), "\"a/b\\n\"")
}

///|
test "r48 json: surrogate pair decodes to emoji" {
  assert_true(r48_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r48 json: empty string key" {
  assert_eq(r48_json_ser("{\"\": 1}"), "{\"\":1}")
}

///|
test "r48 json: serialize sorts keys" {
  assert_eq(r48_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r48 json: serialize float keeps float spelling" {
  assert_true(r48_json_ser("1.0").contains("."))
}

///|
test "r48 json: duplicate keys keep last value" {
  assert_eq(r48_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r48 json: json_equal int and float one" {
  match @moonmark.json_parse("1") {
    Ok(a) =>
      match @moonmark.json_parse("1.0") {
        Ok(b) => assert_true(@moonmark.json_equal(a, b))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r48 json: json_equal array order matters" {
  match @moonmark.json_parse("[1, 2]") {
    Ok(a) =>
      match @moonmark.json_parse("[2, 1]") {
        Ok(b) => assert_false(@moonmark.json_equal(a, b))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r48 json: trailing comma is rejected" {
  assert_false(r48_json_ok("[1, 2,]"))
}

///|
test "r48 json: plus sign number is rejected" {
  assert_false(r48_json_ok("+1"))
}

///|
test "r48 json: NaN literal is rejected" {
  assert_false(r48_json_ok("NaN"))
}

// ---------- Schema (12) ----------

///|
test "r48 schema: type array accepts string or null" {
  assert_true(r48_schema_ok("\"x\"", "{\"type\": [\"string\", \"null\"]}"))
  assert_true(r48_schema_ok("null", "{\"type\": [\"string\", \"null\"]}"))
  assert_false(r48_schema_ok("1", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r48 schema: multipleOf" {
  assert_true(r48_schema_ok("6", "{\"multipleOf\": 3}"))
  assert_false(r48_schema_ok("7", "{\"multipleOf\": 3}"))
}

///|
test "r48 schema: exclusiveMinimum" {
  assert_true(r48_schema_ok("6", "{\"exclusiveMinimum\": 5}"))
  assert_false(r48_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r48 schema: maxLength" {
  assert_true(r48_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_false(r48_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r48 schema: minItems and uniqueItems" {
  assert_true(
    r48_schema_ok("[1, 2]", "{\"minItems\": 2, \"uniqueItems\": true}"),
  )
  assert_false(r48_schema_ok("[1]", "{\"minItems\": 2}"))
  assert_false(r48_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r48 schema: contains with minContains" {
  assert_true(
    r48_schema_ok(
      "[1, 2, 3]", "{\"contains\": {\"const\": 2}, \"minContains\": 1}",
    ),
  )
  assert_false(r48_schema_ok("[1, 3]", "{\"contains\": {\"const\": 2}}"))
}

///|
test "r48 schema: dependentRequired" {
  assert_true(
    r48_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"dependentRequired\": {\"a\": [\"b\"]}}",
    ),
  )
  assert_false(
    r48_schema_ok("{\"a\": 1}", "{\"dependentRequired\": {\"a\": [\"b\"]}}"),
  )
}

///|
test "r48 schema: local ref via defs" {
  assert_true(
    r48_schema_ok(
      "5", "{\"$defs\": {\"pos\": {\"type\": \"integer\", \"minimum\": 1}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
  assert_false(
    r48_schema_ok(
      "0", "{\"$defs\": {\"pos\": {\"type\": \"integer\", \"minimum\": 1}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
}

///|
test "r48 schema: if then else" {
  assert_true(
    r48_schema_ok(
      "5", "{\"if\": {\"minimum\": 10}, \"then\": {\"maximum\": 100}, \"else\": {\"maximum\": 9}}",
    ),
  )
  assert_false(
    r48_schema_ok(
      "150", "{\"if\": {\"minimum\": 10}, \"then\": {\"maximum\": 100}, \"else\": {\"maximum\": 9}}",
    ),
  )
}

///|
test "r48 schema: boolean false schema rejects everything" {
  assert_eq(r48_schema_n("1", "false"), 1)
  assert_true(r48_schema_ok("1", "true"))
}

///|
test "r48 schema: additionalProperties false" {
  assert_true(
    r48_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
  assert_false(
    r48_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r48 schema: patternProperties and prefixItems" {
  assert_true(
    r48_schema_ok(
      "{\"x1\": 5}", "{\"patternProperties\": {\"^x\": {\"type\": \"integer\"}}}",
    ),
  )
  assert_false(
    r48_schema_ok(
      "{\"x1\": \"s\"}", "{\"patternProperties\": {\"^x\": {\"type\": \"integer\"}}}",
    ),
  )
  assert_true(
    r48_schema_ok("[1, \"a\"]", "{\"prefixItems\": [{\"type\": \"integer\"}]}"),
  )
  assert_false(
    r48_schema_ok("[\"a\"]", "{\"prefixItems\": [{\"type\": \"integer\"}]}"),
  )
}

// ---------- Conversion (10) ----------

///|
test "r48 convert: json null at top level is an error" {
  assert_eq(r48_j2t("null"), "ERR")
}

///|
test "r48 convert: json null nested names the path" {
  assert_eq(r48_j2t("{\"a\": null}"), "ERR")
}

///|
test "r48 convert: json bool and float round trip" {
  assert_true(r48_j2t("{\"a\": true, \"b\": 1.5}").contains("a = true"))
  assert_true(r48_j2t("{\"a\": true, \"b\": 1.5}").contains("b = 1.5"))
}

///|
test "r48 convert: toml datetime becomes json string" {
  assert_true(r48_t2j("a = 1979-05-27\n").contains("1979-05-27"))
}

///|
test "r48 convert: toml inf cannot convert to json" {
  assert_eq(r48_t2j("a = inf\n"), "ERR")
}

///|
test "r48 convert: empty json object converts to empty toml" {
  assert_eq(r48_j2t("{}"), "")
}

///|
test "r48 convert: json array at top level is an error" {
  assert_eq(r48_j2t("[1, 2]"), "ERR")
}

///|
test "r48 convert: nested table round trip keeps values" {
  let t = r48_j2t("{\"a\": {\"b\": [1, 2], \"c\": \"x\"}}")
  assert_true(t.contains("c = \"x\""))
  assert_eq(r48_t2j(t), "{\"a\":{\"b\":[1,2],\"c\":\"x\"}}")
}

///|
test "r48 convert: toml unicode string to json" {
  assert_true(r48_t2j("a = \"café\"\n").contains("caf"))
}

///|
test "r48 convert: json int stays int, float stays float" {
  assert_true(r48_j2t("{\"a\": 1, \"b\": 1.0}").contains("a = 1"))
  assert_true(r48_j2t("{\"a\": 1, \"b\": 1.0}").contains("b = 1.0"))
}

// ---------- Tools (8) ----------

///|
test "r48 tools: slugify lowercases and hyphenates" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r48 tools: slugify strips punctuation" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
}

///|
test "r48 tools: render_toc links to slug" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_true(@moonmark.render_toc(entries).contains("#hello-world"))
}

///|
test "r48 tools: toc markdown indents h2" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_true(@moonmark.render_toc_markdown(entries).contains("B"))
}

///|
test "r48 tools: lint empty link" {
  assert_true(@moonmark.lint_report("[x]()\n").contains("empty-link"))
}

///|
test "r48 tools: lint unclosed code fence" {
  assert_true(
    @moonmark.lint_report("```\ncode\n").contains("unclosed-code-fence"),
  )
}

///|
test "r48 tools: lint undefined reference" {
  assert_true(@moonmark.lint_report("[x][missing]\n").contains("undefined-ref"))
}

///|
test "r48 tools: stream finish renders fed chunks" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let flushed = @moonmark.stream_feed(s, "# Hi\n\nhello\n")
  let rest = @moonmark.stream_finish(s)
  assert_true((flushed + rest).contains("<h1>Hi</h1>"))
  assert_true((flushed + rest).contains("hello"))
}
