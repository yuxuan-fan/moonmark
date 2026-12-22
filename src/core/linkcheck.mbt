///|
/// Dead-link detection for the linter.
///
/// MoonBit has no synchronous HTTP client in the CLI, so this
/// module splits the work in two:
/// - `collect_http_links` (pure): find every http/https link in
///   a document — inline links and images, reference definitions,
///   angle autolinks, and bare GFM autolinks — with line numbers,
///   skipping fenced code blocks and inline code spans.
/// - `check_links_with_statuses` (pure): given a map of url ->
///   HTTP status code (produced by an external checker, e.g.
///   `scripts/moonmark --check-links`, which uses curl), report
///   dead links and redirects as `LintIssue`s. Tests feed fake
///   statuses, so they never touch the network.
/// A link with no status entry is simply not checked — it stays
/// silent instead of being reported as unknown, so a partial
/// check never cries wolf.

///|
/// One http/https link found in the source, with its 1-based
/// line number.
pub(all) struct LinkCheck {
  url : String
  line : Int32
}

///|
/// Collect every http/https destination in `input`, in document
/// order, deduplicated (the first occurrence wins). Inline links
/// and images, link reference definitions, `<https://...>`
/// autolinks, and bare `https://...` / `www....` autolinks are
/// all found; `mailto:`, `ftp:`, relative and `#anchor`
/// destinations are ignored, as are links inside fenced code
/// blocks and inline code spans.
pub fn collect_http_links(input : String) -> Array[LinkCheck] {
  let lines = @internal.split_lines(input)
  let found = []
  let seen = Map([])
  let mut in_fence = false
  let mut fence_char = '`'
  let mut fence_len = 0
  let mut i = 0
  while i < lines.length() {
    let line = lines[i]
    if in_fence {
      if is_fence_close(line, fence_char, fence_len) {
        in_fence = false
      }
      i += 1
      continue
    }
    match fence_open(line) {
      Some((ch, len)) => {
        in_fence = true
        fence_char = ch
        fence_len = len
        i += 1
        continue
      }
      None => ()
    }
    scan_line_http_links(line, i + 1, found, seen)
    i += 1
  }
  found
}

///|
/// Scan one line (outside fenced code) for http/https links.
fn scan_line_http_links(
  line : Array[Char],
  lineno : Int32,
  found : Array[LinkCheck],
  seen : Map[String, Bool],
) -> Unit {
  let mut i = 0
  while i < line.length() {
    let c = line[i]
    if c == '`' {
      let next = skip_code_span(line, i)
      i = if next == i { i + 1 } else { next }
      continue
    }
    if c == '[' && (i == 0 || line[i - 1] != '\\') {
      match find_label_end(line, i) {
        Some(end) => {
          if end + 1 < line.length() && line[end + 1] == '(' {
            // Inline link or image `[text](dest)`.
            match find_inline_dest_end(line, end + 1) {
              Some(close) => {
                let inside = @internal.chars_to_string(
                  @internal.sub_chars(line, end + 2, close),
                )
                match inline_dest_url(inside) {
                  Some(url) => add_http_link(url, lineno, found, seen)
                  None => ()
                }
                i = close + 1
              }
              None => i = end + 1
            }
            continue
          }
          if end + 1 < line.length() && line[end + 1] == ':' {
            // Reference definition `[label]: dest`.
            let dest = @internal.chars_to_string(
              @internal.sub_chars(line, end + 2, line.length()),
            )
            match ref_def_url(dest) {
              Some(url) => add_http_link(url, lineno, found, seen)
              None => ()
            }
            i = line.length()
            continue
          }
          i = end + 1
          continue
        }
        None => ()
      }
    }
    if c == '<' {
      // Angle autolink `<https://...>`: no spaces inside.
      match find_angle_end(line, i + 1) {
        Some(end) => {
          let inner = @internal.chars_to_string(
            @internal.sub_chars(line, i + 1, end),
          )
          if is_http_url(inner) {
            add_http_link(inner, lineno, found, seen)
          }
          i = end + 1
          continue
        }
        None => ()
      }
    }
    // Bare GFM autolink (`https://...`, `www....`).
    match try_autolink_at(line, i) {
      Some((href, _, end_pos)) => {
        if is_http_url(href) {
          add_http_link(href, lineno, found, seen)
        }
        i = end_pos
        continue
      }
      None => ()
    }
    i += 1
  }
}

///|
/// Extract the destination from an inline link's `(...)`
/// contents: `<dest>` or the first whitespace-separated token.
/// Returns it only when it is an http/https URL.
fn inline_dest_url(inside : String) -> String? {
  let chars = inside.to_array()
  let mut i = 0
  while i < chars.length() && (chars[i] == ' ' || chars[i] == '\t') {
    i += 1
  }
  if i >= chars.length() {
    return None
  }
  if chars[i] == '<' {
    let mut j = i + 1
    while j < chars.length() && chars[j] != '>' {
      j += 1
    }
    if j >= chars.length() {
      return None
    }
    let url = @internal.chars_to_string(@internal.sub_chars(chars, i + 1, j))
    if is_http_url(url) {
      return Some(url)
    }
    return None
  }
  let mut j = i
  while j < chars.length() && chars[j] != ' ' && chars[j] != '\t' {
    j += 1
  }
  let url = @internal.chars_to_string(@internal.sub_chars(chars, i, j))
  if is_http_url(url) {
    return Some(url)
  }
  None
}

///|
/// Extract the destination from a reference definition's tail
/// (`[label]:` has already been consumed): `<dest>` or the
/// first whitespace-separated token, http/https only.
fn ref_def_url(tail : String) -> String? {
  // A definition tail has the same shape as an inline
  // destination, so the same parser applies.
  inline_dest_url(tail)
}

///|
/// Index of the next `>` after `start`, or None. (No escape
/// handling: autolinks do not allow spaces or escapes inside.)
fn find_angle_end(line : Array[Char], start : Int32) -> Int32? {
  let mut i = start
  while i < line.length() {
    if line[i] == '>' {
      return Some(i)
    }
    if line[i] == ' ' || line[i] == '\t' || line[i] == '\n' {
      return None
    }
    i += 1
  }
  None
}

///|
/// True when `url` starts with `http://` or `https://`.
fn is_http_url(url : String) -> Bool {
  url.has_prefix("http://") || url.has_prefix("https://")
}

///|
/// Record a link unless this exact URL was already found
/// (first occurrence wins).
fn add_http_link(
  url : String,
  lineno : Int32,
  found : Array[LinkCheck],
  seen : Map[String, Bool],
) -> Unit {
  match seen.get(url) {
    Some(_) => ()
    None => {
      seen.set(url, true)
      found.push(LinkCheck::{ url, line: lineno, })
    }
  }
}

// ---------------------------------------------------------------------
// Status classification (pure; the network lives elsewhere)
// ---------------------------------------------------------------------

///|
/// Classify an HTTP status code: 2xx is fine, 3xx is a redirect
/// (the link still works, but points at a moved resource), 4xx
/// and 5xx are dead, and anything else (0 / timeout / DNS
/// failure / no response) is unknown.
pub fn link_status_label(code : Int32) -> String {
  if code >= 200 && code < 300 {
    "ok"
  } else if code >= 300 && code < 400 {
    "redirect"
  } else if code >= 400 && code < 600 {
    "broken"
  } else {
    "unknown"
  }
}

///|
/// Check the http/https links in `input` against `statuses`
/// (url -> HTTP status code, as produced by an external checker).
/// Returns one `LintIssue` per dead link (`dead-link`, 4xx/5xx)
/// and per redirect (`link-redirect`, 3xx). Links with no entry
/// in `statuses`, and links whose check failed (code 0 /
/// unknown), are skipped silently.
pub fn check_links_with_statuses(
  input : String,
  statuses : Map[String, Int32],
) -> Array[LintIssue] {
  let issues = []
  for link in collect_http_links(input) {
    match statuses.get(link.url) {
      Some(code) =>
        match link_status_label(code) {
          "broken" =>
            issues.push(LintIssue::{
              line: link.line,
              rule: "dead-link",
              message: "Link " +
              link.url +
              " is dead (HTTP " +
              code.to_string() +
              ")",
            })
          "redirect" =>
            issues.push(LintIssue::{
              line: link.line,
              rule: "link-redirect",
              message: "Link " +
              link.url +
              " redirects (HTTP " +
              code.to_string() +
              "); update it to the final URL",
            })
          _ => ()
        }
      None => ()
    }
  }
  issues
}

///|
/// Human-readable dead-link report for `input` checked against
/// `statuses`: one line per dead link / redirect, plus a summary
/// count of checked, dead, redirected and unchecked links.
pub fn link_check_report(
  input : String,
  statuses : Map[String, Int32],
) -> String {
  let links = collect_http_links(input)
  let issues = check_links_with_statuses(input, statuses)
  let mut checked = 0
  let mut dead = 0
  let mut redirects = 0
  for link in links {
    match statuses.get(link.url) {
      Some(code) => {
        checked += 1
        match link_status_label(code) {
          "broken" => dead += 1
          "redirect" => redirects += 1
          _ => ()
        }
      }
      None => ()
    }
  }
  let sb = StringBuilder()
  if links.length() == 0 {
    sb.write_string("moonmark link check: no http(s) links found\n")
    return sb.to_string()
  }
  sb.write_string(
    "moonmark link check: " +
    checked.to_string() +
    " checked, " +
    dead.to_string() +
    " dead, " +
    redirects.to_string() +
    " redirect(s), " +
    (links.length() - checked).to_string() +
    " unchecked\n",
  )
  for issue in issues {
    sb.write_string(
      "line " +
      issue.line.to_string() +
      " [" +
      issue.rule +
      "] " +
      issue.message +
      "\n",
    )
  }
  sb.to_string()
}

///|
/// Machine-readable list of the http/https links in `input`,
/// one `line<TAB>url` per line, for the `--links` CLI flag (the
/// `scripts/moonmark --check-links` wrapper feeds these URLs to
/// curl).
pub fn http_links_report(input : String) -> String {
  let sb = StringBuilder()
  for link in collect_http_links(input) {
    sb.write_string(link.line.to_string() + "\t" + link.url + "\n")
  }
  sb.to_string()
}
