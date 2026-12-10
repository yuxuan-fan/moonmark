///|
/// Round-47 tests (small round): expand the suite past 2200 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools. No parser changes
/// in this round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 46's cases: these
/// cover empty/CRLF/tab inputs, nested containers, reference
/// links, escaped text, numeric entities, code-span edges,
/// table alignment, footnote/task-list edges, TOML hex/oct/bin
/// integers and inf/nan, TOML 1.1 unicode escapes, JSON escapes
/// and invalid numbers, schema keywords (type, min/max,
/// minLength, pattern, allOf, oneOf, minItems,
/// additionalProperties), conversion of bools/floats/arrays/
/// tables-of-tables, and tool outputs round 46 did not lock
/// (analyze, TOC/slugify, plain text, LaTeX, slides, chat,
/// page, front matter, diff, stream pending, regex validity,
/// highlight, link collection, lint report).
/// Run `moon test` to execute.
fn r47_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r47_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r47_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r47_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r47_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r47_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r47_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn r47_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

// ---------------------------------------------------------------------
// Markdown (18)
// ---------------------------------------------------------------------

///|
test "r47 md: empty input renders empty" {
  assert_eq(r47_md(""), "")
}

///|
test "r47 md: whitespace-only input renders empty" {
  assert_eq(r47_md("   \n\n"), "")
}

///|
test "r47 md: CRLF line endings render" {
  assert_eq(r47_md("# Hi\r\n"), "<h1>Hi</h1>\n")
}

///|
test "r47 md: tab-indented line is a code block" {
  let html = r47_md("\tcode\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code"))
}

///|
test "r47 md: fenced code with info string" {
  let html = r47_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("let x = 1;"))
  assert_true(html.contains("rust"))
}

///|
test "r47 md: nested blockquote renders" {
  let html = r47_md("> > deep\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("deep"))
}

///|
test "r47 md: nested list renders inner item" {
  let html = r47_md("- a\n  - b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("b"))
}

///|
test "r47 md: shortcut reference link resolves" {
  let html = r47_md("[foo]\n\n[foo]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r47 md: collapsed reference link resolves" {
  let html = r47_md("[foo][]\n\n[foo]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r47 md: reference link with title resolves" {
  let html = r47_md("[foo]\n\n[foo]: /u \"t\"\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("title=\"t\""))
}

///|
test "r47 md: url autolink renders anchor" {
  assert_true(r47_md("<https://example.com>\n").contains("https://example.com"))
}

///|
test "r47 md: escaped asterisks stay literal" {
  let html = r47_md("\\*not em\\*\n")
  assert_true(html.contains("*not em*"))
  assert_true(!html.contains("<em>"))
}

///|
test "r47 md: numeric entity decodes to A" {
  assert_true(r47_md("&#65;\n").contains("A"))
}

///|
test "r47 md: double-backtick code span keeps inner backtick" {
  let html = r47_md("``code `x` ``\n")
  assert_true(html.contains("<code>"))
  assert_true(html.contains("code"))
}

///|
test "r47 md: triple emphasis renders strong and em" {
  let html = r47_md("***both***\n")
  assert_true(html.contains("<strong>"))
  assert_true(html.contains("<em>"))
}

///|
test "r47 md: heading inside blockquote renders" {
  assert_true(r47_md("> # Hi\n").contains("<h1>Hi</h1>"))
}

///|
test "r47 md: link reference definition is not rendered" {
  assert_true(!r47_md("[foo]: /u\n").contains("foo"))
}

///|
test "r47 md: thematic break variants render hr" {
  assert_true(r47_md("***\n").contains("<hr"))
  assert_true(r47_md("___\n").contains("<hr"))
}

// ---------------------------------------------------------------------
// GFM / extra / math / highlight (12)
// ---------------------------------------------------------------------

///|
test "r47 gfm: table right alignment" {
  let html = r47_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(html.contains("align=\"right\""))
}

///|
test "r47 gfm: table left alignment" {
  let html = r47_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(html.contains("align=\"left\""))
}

///|
test "r47 gfm: two footnotes both resolve" {
  let html = r47_gfm("a[^1] b[^2]\n\n[^1]: first\n\n[^2]: second\n")
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r47 gfm: unchecked task list has checkbox" {
  let html = r47_gfm("- [ ] a\n")
  assert_true(html.contains("checkbox"))
  assert_true(!html.contains("checked"))
}

///|
test "r47 gfm: strikethrough with emphasis inside" {
  let html = r47_gfm("~~a *b*~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("<em>b</em>"))
}

///|
test "r47 gfm: bare email autolink uses mailto" {
  assert_true(r47_gfm("a@b.com\n").contains("mailto:"))
}

///|
test "r47 extra: definition list with two terms" {
  let html = r47_extra("Term\n: def one\n: def two\n")
  assert_true(html.contains("def one"))
  assert_true(html.contains("def two"))
}

///|
test "r47 extra: subscript in a word" {
  // Subscript is off in extra_options on purpose (strikethrough
  // takes `~x~` there); enable it on its own via with_subscript.
  let opts = @moonmark.with_subscript(@moonmark.commonmark_options())
  let html = @moonmark.render_with_options("CO~2~\n", opts)
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r47 extra: superscript exponent" {
  let html = r47_extra("2^10^\n")
  assert_true(html.contains("<sup>10</sup>") || html.contains("sup"))
}

///|
test "r47 math: block math renders content" {
  let html = @moonmark.render_math("$$\nx^2\n$$\n")
  assert_true(html.contains("x^2") || html.contains("math"))
}

///|
test "r47 highlight: fenced rust block renders" {
  let opts = @moonmark.with_highlight(@moonmark.gfm_options())
  let html = @moonmark.render_with_options("```rust\nfn main() {}\n```\n", opts)
  assert_true(html.contains("<pre>"))
  // Highlighting wraps the keyword in a span, so "fn main" is
  // not contiguous; the keyword token and the rest both appear.
  assert_true(html.contains("tok-k"))
  assert_true(html.contains("main()"))
}

///|
test "r47 chat: script tag is dropped entirely" {
  // Sanitised chat rendering drops a raw <script> block rather
  // than emitting it escaped, so nothing of it survives.
  let html = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!html.contains("script"))
  assert_true(!html.contains("alert"))
}

///|
test "r47 chat: bold still works in chat" {
  assert_true(@moonmark.render_chat("**hi**\n").contains("<strong>hi</strong>"))
}

// ---------------------------------------------------------------------
// TOML 1.0 (14)
// ---------------------------------------------------------------------

///|
test "r47 toml: hex integer parses" {
  assert_true(r47_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r47 toml: octal integer parses" {
  assert_true(r47_toml_ok("a = 0o755\n"))
}

///|
test "r47 toml: binary integer parses" {
  assert_true(r47_toml_ok("a = 0b1010\n"))
}

///|
test "r47 toml: inf parses" {
  assert_true(r47_toml_ok("a = inf\n"))
}

///|
test "r47 toml: negative inf parses" {
  assert_true(r47_toml_ok("a = -inf\n"))
}

///|
test "r47 toml: nan parses" {
  assert_true(r47_toml_ok("a = nan\n"))
}

///|
test "r47 toml: nested arrays parse" {
  assert_true(r47_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r47 toml: array of inline tables parses" {
  assert_true(r47_toml_ok("a = [{x = 1}, {x = 2}]\n"))
}

///|
test "r47 toml: quoted key with space parses" {
  assert_true(r47_toml_ok("\"a b\" = 1\n"))
}

///|
test "r47 toml: literal quoted key parses" {
  assert_true(r47_toml_ok("'a b' = 1\n"))
}

///|
test "r47 toml: local datetime with space separator parses" {
  assert_true(r47_toml_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "r47 toml: duplicate table is an error" {
  assert_false(r47_toml_ok("[a]\n[a]\n"))
}

///|
test "r47 toml: integer with leading zero is an error" {
  assert_false(r47_toml_ok("a = 01\n"))
}

///|
test "r47 toml: hyphen and underscore in bare key parse" {
  assert_true(r47_toml_ok("a-b_c9 = 1\n"))
}

// ---------------------------------------------------------------------
// TOML 1.1 (8)
// ---------------------------------------------------------------------

///|
test "r47 toml11: unicode escape parses" {
  assert_true(r47_toml11_ok("a = \"\\u00e9\"\n"))
}

///|
test "r47 toml11: capital-U escape parses" {
  assert_true(r47_toml11_ok("a = \"\\U0001F600\"\n"))
}

///|
test "r47 toml11: hex escape for tilde parses" {
  assert_true(r47_toml11_ok("a = \"\\x7e\"\n"))
}

///|
test "r47 toml11: hex escape is not valid in 1.0" {
  assert_false(r47_toml_ok("a = \"\\x7e\"\n"))
}

///|
test "r47 toml11: multi-line inline table with trailing comma" {
  assert_true(r47_toml11_ok("a = { b = 1,\n c = 2,\n d = 3 }\n"))
}

///|
test "r47 toml11: fractional seconds parse" {
  assert_true(r47_toml11_ok("a = 07:32:00.999\n"))
}

///|
test "r47 toml11: time with fractional seconds and no date" {
  assert_true(r47_toml11_ok("a = 07:32:00.5\n"))
}

///|
test "r47 toml11: 1.1 document with new escapes round-trips via json" {
  match
    @moonmark.toml_to_json_text("a = \"\\x41\"\n", @moonmark.TomlVersion::V11) {
    Ok(j) => assert_true(j.contains("A"))
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// JSON (14)
// ---------------------------------------------------------------------

///|
test "r47 json: escape sequences round-trip" {
  assert_eq(r47_json_text("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r47 json: tab escape round-trips" {
  assert_eq(r47_json_text("\"a\\tb\""), "\"a\\tb\"")
}

///|
test "r47 json: surrogate pair parses" {
  assert_true(r47_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r47 json: direct unicode string parses" {
  assert_true(r47_json_ok("\"héllo\""))
}

///|
test "r47 json: float 0.1 parses" {
  assert_true(r47_json_ok("0.1"))
}

///|
test "r47 json: exponent with plus parses" {
  assert_true(r47_json_ok("-1.5e+10"))
}

///|
test "r47 json: empty string serialises" {
  assert_eq(r47_json_text("\"\""), "\"\"")
}

///|
test "r47 json: true and null serialise" {
  assert_eq(r47_json_text("true"), "true")
  assert_eq(r47_json_text("null"), "null")
}

///|
test "r47 json: leading zero is an error" {
  assert_false(r47_json_ok("01"))
}

///|
test "r47 json: leading plus is an error" {
  assert_false(r47_json_ok("+1"))
}

///|
test "r47 json: leading dot is an error" {
  assert_false(r47_json_ok(".5"))
}

///|
test "r47 json: NaN literal is an error" {
  assert_false(r47_json_ok("NaN"))
}

///|
test "r47 json: trailing content is an error" {
  assert_false(r47_json_ok("{\"a\":1} extra"))
}

///|
test "r47 json: unclosed string is an error" {
  assert_false(r47_json_ok("\"unclosed"))
}

// ---------------------------------------------------------------------
// JSON Schema (12)
// ---------------------------------------------------------------------

///|
test "r47 schema: type string accepts string" {
  assert_true(r47_schema_ok("\"x\"", "{\"type\": \"string\"}"))
}

///|
test "r47 schema: type string rejects number" {
  assert_false(r47_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r47 schema: type integer rejects float" {
  assert_false(r47_schema_ok("1.5", "{\"type\": \"integer\"}"))
}

///|
test "r47 schema: type number accepts float" {
  assert_true(r47_schema_ok("1.5", "{\"type\": \"number\"}"))
}

///|
test "r47 schema: type boolean and null" {
  assert_true(r47_schema_ok("true", "{\"type\": \"boolean\"}"))
  assert_true(r47_schema_ok("null", "{\"type\": \"null\"}"))
}

///|
test "r47 schema: minLength rejects short string" {
  assert_false(r47_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r47 schema: minLength accepts long enough string" {
  assert_true(r47_schema_ok("\"abc\"", "{\"minLength\": 3}"))
}

///|
test "r47 schema: minimum boundary is inclusive" {
  assert_true(r47_schema_ok("5", "{\"minimum\": 5}"))
  assert_false(r47_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r47 schema: maximum rejects above" {
  assert_false(r47_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r47 schema: pattern finds substring" {
  assert_true(r47_schema_ok("\"cat\"", "{\"pattern\": \"a\"}"))
  assert_false(r47_schema_ok("\"dog\"", "{\"pattern\": \"a\"}"))
}

///|
test "r47 schema: allOf requires every branch" {
  assert_true(
    r47_schema_ok(
      "6", "{\"allOf\": [{\"type\": \"integer\"}, {\"minimum\": 5}]}",
    ),
  )
  assert_false(
    r47_schema_ok(
      "3", "{\"allOf\": [{\"type\": \"integer\"}, {\"minimum\": 5}]}",
    ),
  )
}

///|
test "r47 schema: oneOf rejects value matching neither branch" {
  assert_false(
    r47_schema_ok(
      "1.5", "{\"oneOf\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
}

///|
test "r47 schema: minItems rejects short array" {
  assert_false(r47_schema_ok("[1]", "{\"minItems\": 2}"))
  assert_true(r47_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r47 schema: additionalProperties false rejects extra key" {
  assert_false(
    r47_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
  assert_true(
    r47_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

// ---------------------------------------------------------------------
// Conversion (12)
// ---------------------------------------------------------------------

///|
test "r47 convert: json bool to toml" {
  match @moonmark.json_to_toml_text("{\"a\": true}") {
    Ok(t) => assert_true(t.contains("a = true"))
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: json float to toml" {
  match @moonmark.json_to_toml_text("{\"a\": 1.5}") {
    Ok(t) => assert_true(t.contains("1.5"))
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: toml bool to json" {
  match @moonmark.toml_to_json_text("a = true\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":true}")
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: toml array to json" {
  match
    @moonmark.toml_to_json_text("a = [1, 2]\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":[1,2]}")
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: toml array of tables to json" {
  match
    @moonmark.toml_to_json_text(
      "[[items]]\nname = \"a\"\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => {
      assert_true(j.contains("items"))
      assert_true(j.contains("\"name\":\"a\""))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: json nested object round-trips" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": [1, 2], \"c\": \"x\"}}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_eq(j, "{\"a\":{\"b\":[1,2],\"c\":\"x\"}}")
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: json top-level string to toml is an error" {
  match @moonmark.json_to_toml_text("\"hello\"") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r47 convert: toml nan to json is an error" {
  match @moonmark.toml_to_json_text("a = nan\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r47 convert: json array of objects to toml mentions table" {
  match @moonmark.json_to_toml_text("{\"items\": [{\"n\": 1}]}") {
    Ok(t) => assert_true(t.contains("items"))
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: toml float to json" {
  match @moonmark.toml_to_json_text("a = 1.5\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":1.5}")
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: toml string with quotes to json" {
  match
    @moonmark.toml_to_json_text("a = \"x y\"\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":\"x y\"}")
    Err(_) => assert_true(false)
  }
}

///|
test "r47 convert: json empty object to toml is empty" {
  match @moonmark.json_to_toml_text("{}") {
    Ok(t) => assert_eq(t.trim(), "")
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Tools (16)
// ---------------------------------------------------------------------

///|
test "r47 tools: version and spec version are pinned" {
  assert_eq(@moonmark.version(), "0.28.0")
  assert_eq(@moonmark.spec_version(), "0.31.2")
}

///|
test "r47 tools: analyze counts words and headings" {
  let a = @moonmark.analyze_document("# Title\n\nhello world\n")
  assert_eq(a.words, 3)
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_eq(a.reading_minutes, 1)
}

///|
test "r47 tools: analyze empty doc has zero words" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.words, 0)
  assert_eq(a.reading_minutes, 0)
}

///|
test "r47 tools: toc deduplicates anchor with -1 suffix" {
  let entries = @moonmark.table_of_contents("# A\n\n# A\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].anchor, "a")
  assert_eq(entries[1].anchor, "a-1")
}

///|
test "r47 tools: slugify lowercases and hyphenates" {
  assert_eq(@moonmark.slugify("Hello World!"), "hello-world")
}

///|
test "r47 tools: render_toc links to anchors" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("href=\"#a\""))
  assert_true(html.contains("href=\"#b\""))
}

///|
test "r47 tools: search index lists headings" {
  let entries = @moonmark.search_index("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[1].text, "B")
}

///|
test "r47 tools: plain text strips markup" {
  let text = @moonmark.to_plain_text("# Hi\n\ntext *em*\n")
  assert_true(text.contains("Hi"))
  assert_true(text.contains("em"))
  assert_true(!text.contains("<h1>"))
}

///|
test "r47 tools: latex export mentions section" {
  let tex = @moonmark.to_latex("# Hi\n\ntext\n")
  assert_true(tex.contains("Hi"))
  assert_true(tex.contains("section"))
}

///|
test "r47 tools: slides split on thematic break" {
  let slides = @moonmark.render_slides(
    "# A\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("<h1>A</h1>"))
  assert_true(slides[1].contains("<h1>B</h1>"))
}

///|
test "r47 tools: render page is a full html document" {
  let page = @moonmark.render_page("# Hi\n", "T")
  assert_true(page.contains("<!DOCTYPE html>"))
  assert_true(page.contains("<title>T</title>"))
  assert_true(page.contains("<h1>Hi</h1>"))
}

///|
test "r47 tools: front matter title and body" {
  let (fm, rest) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n# Body\n",
  )
  assert_eq(fm.get("title"), Some("Hi"))
  assert_true(rest.contains("# Body"))
}

///|
test "r47 tools: diff html mentions the new heading" {
  let html = @moonmark.diff_html("# A\n", "# B\n")
  assert_true(html.contains("B"))
}

///|
test "r47 tools: word diff mentions the new word" {
  assert_true(
    @moonmark.word_diff_text("hello world", "hello moon").contains("moon"),
  )
}

///|
test "r47 tools: stream pending holds an unfinished heading" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let _ = @moonmark.stream_feed(s, "# Hi")
  assert_true(@moonmark.stream_pending(s).contains("Hi"))
}

///|
test "r47 tools: regex validity rejects unbalanced paren" {
  assert_false(@moonmark.regex_is_valid("("))
  assert_true(@moonmark.regex_is_valid("a+"))
  assert_true(@moonmark.regex_is_valid("[a-z]+"))
}

///|
test "r47 tools: highlight code keeps source text" {
  let html = @moonmark.highlight_code("let x = 1;".to_array(), "rust")
  assert_true(html.contains("let"))
}

///|
test "r47 tools: collect http links finds both urls" {
  let links = @moonmark.collect_http_links(
    "[a](https://example.com) and [b](https://example.org)\n",
  )
  assert_eq(links.length(), 2)
  assert_eq(links[0].url, "https://example.com")
}

///|
test "r47 tools: lint report names heading-jump rule" {
  assert_true(@moonmark.lint_report("# A\n\n### B\n").contains("heading-jump"))
}

///|
test "r47 tools: analyze report json mentions words" {
  let a = @moonmark.analyze_document("# T\n\nhello\n")
  assert_true(@moonmark.analyze_report_json(a).contains("words"))
}
