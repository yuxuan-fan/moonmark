///|
/// Editor state for the online Markdown editor application:
/// one JSON object combining document analysis (word count,
/// reading time), the heading outline and lint warnings, all
/// computed from the same parse the renderer uses. The editor
/// page calls this on every keystroke; it contains no
/// Markdown logic of its own.
///
/// Shape: { "words", "chars", "reading_minutes",
///          "outline": [{ "level", "text", "anchor" }],
///          "lint": [{ "line", "rule", "message" }],
///          "issues": [String] }
/// `issues` are the heading-structure problems from
/// `analyze_document`; `lint` is the line-level linter.
pub fn editor_state_json(input : String) -> String {
  let analysis = analyze_document(input)
  let outline = table_of_contents(input)
  let issues = lint(input)
  let sb = StringBuilder()
  sb.write_string("{")
  sb.write_string("\"words\":" + analysis.words.to_string() + ",")
  sb.write_string("\"chars\":" + analysis.chars.to_string() + ",")
  sb.write_string(
    "\"reading_minutes\":" + analysis.reading_minutes.to_string() + ",",
  )
  sb.write_string("\"outline\":[")
  let mut i = 0
  while i < outline.length() {
    if i > 0 {
      sb.write_string(",")
    }
    let e = outline[i]
    sb.write_string(
      "{\"level\":" +
      e.level.to_string() +
      ",\"text\":\"" +
      json_escape_editor(e.text) +
      "\",\"anchor\":\"" +
      json_escape_editor(e.anchor) +
      "\"}",
    )
    i += 1
  }
  sb.write_string("],\"lint\":[")
  i = 0
  while i < issues.length() {
    if i > 0 {
      sb.write_string(",")
    }
    let issue = issues[i]
    sb.write_string(
      "{\"line\":" +
      issue.line.to_string() +
      ",\"rule\":\"" +
      json_escape_editor(issue.rule) +
      "\",\"message\":\"" +
      json_escape_editor(issue.message) +
      "\"}",
    )
    i += 1
  }
  sb.write_string("],\"issues\":[")
  i = 0
  while i < analysis.issues.length() {
    if i > 0 {
      sb.write_string(",")
    }
    sb.write_string("\"" + json_escape_editor(analysis.issues[i]) + "\"")
    i += 1
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Escape a string for a JSON string literal.
fn json_escape_editor(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c.to_int() {
      34 => sb.write_string("\\\"")
      92 => sb.write_string("\\\\")
      10 => sb.write_string("\\n")
      13 => sb.write_string("\\r")
      9 => sb.write_string("\\t")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}
