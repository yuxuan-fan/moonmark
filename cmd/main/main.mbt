///|
/// CLI for moonmark: render Markdown to HTML.
///
/// Usage:
///   moon run cmd/main                                  render a built-in sample
///   moon run cmd/main -- "# Hello"                     render the argument
///   moon run cmd/main -- --gfm "# A" "# B"            GFM on, inputs joined
///   moon run cmd/main -- --stats "# Hi"               also print statistics
///   moon run cmd/main -- --page "# Hi"                full HTML document
///   moon run cmd/main -- --bench "# Hi"               time 100 renders
///   moon run cmd/main -- --lint "# Hi"                lint the Markdown
///   moon run cmd/main -- --highlight "# Hi"           highlight fenced code blocks
///   moon run cmd/main -- --links "# Hi"               list http(s) links (line<TAB>url)
///   moon run cmd/main -- --diff "# A" "# B"           diff two documents (block-level)
///   moon run cmd/main -- --latex "# Hi"              export to LaTeX
///   moon run cmd/main -- --text "# Hi"               export to plain text
///   moon run cmd/main -- --html-to-md "<h1>Hi</h1>"  convert HTML to Markdown
///   moon run cmd/main -- --analyze "# Hi"           outline + reading stats
///   moon run cmd/main -- --analyze-json "# Hi"      same, as JSON
///   moon run cmd/main -- --deflist "T\n: D"        definition lists
///   moon run cmd/main -- --sup "x^2^"               superscript
///   moon run cmd/main -- --sub "H~2~O"              subscript (needs strikethrough off)
///   moon run cmd/main -- --extra "T\n: D"          GFM + definition lists + superscript
///   moon run cmd/main -- --math "$x^2$"            math formulas ($...$ / $$...$$)
///   moon run cmd/main -- --math --extra "$x^2$"    math + GFM + definition lists + superscript
///   moon run cmd/main -- --toml 'a = 1'            parse input as TOML (v1.0), print JSON
///   moon run cmd/main -- --toml-json 'a = 1'       same as --toml, explicit
///   moon run cmd/main -- --toml11 'a = 1'          parse input as TOML v1.1
///   moon run cmd/main -- --toml-bench 'a = 1'      time 100 TOML parses
///   moon run cmd/main -- --toml-serialize 'a=1'    parse TOML, print it back as TOML
///   moon run cmd/main -- --toml-serialize-bench 'a=1'  time 100 TOML serialisations
///   moon run cmd/main -- --json '{"a": 1}'         parse input as JSON, print normalised JSON
///   moon run cmd/main -- --json-bench '{"a": 1}'   time 100 JSON parses
///   moon run cmd/main -- --yaml 'a: 1'             parse input as YAML 1.2,
///                                                 print JSON
///   moon run cmd/main -- --yaml-json 'a: 1'        same as --yaml, explicit
///   moon run cmd/main -- --json-to-toml '{"a": 1}' convert JSON to TOML (null is an error)
///   moon run cmd/main -- --schema-check '{"type":"object"}' '{"a":1}'  validate the second input (JSON) against the first (JSON Schema); prints "valid" or the errors
///   moon run cmd/main -- --toml-schema-check '{"type":"object"}' 'a = 1'  same, but the second input is TOML (combine with --toml11 for v1.1)
///   moon run cmd/main -- --schema-format ...  with --schema-check: assert `format` too (off by default)
///   moon run cmd/main -- --schema-max-ref-depth=64 ...  with --schema-check: raise the $ref depth cap (default 32)
///   moon run cmd/main -- --schema-register=URI=JSON ...  with --schema-check: register an external schema for $ref (repeatable)
///   moon run cmd/main -- --toml-to-json 'a = 1'    convert TOML to plain JSON (combine with
///                                                 --toml11 for v1.1; inf/nan are an error)
///   moon run cmd/main -- --convert=yaml 'a = 1'    convert a config (YAML/TOML/JSON,
///                                                 auto-detected) to YAML; --convert=toml:yaml
///                                                 names the source format explicitly
///   moon run cmd/main -- --config-check 'a: 1'     validate a config's syntax (auto-detected);
///                                                 add a second input (JSON Schema) to also
///                                                 validate against it
///   moon run cmd/main -- --bench-mb               time MB-scale renders/parses
///                                                 (docs are generated in
///                                                 process: a 1.2 MB argv
///                                                 would exceed the OS
///                                                 per-argument limit)
///   moon run cmd/main -- --version                    print the version
///   moon run cmd/main -- --help                       print this help
///
/// File input: MoonBit has no synchronous file IO, so files are
/// read by the `scripts/moonmark` wrapper (it cats each file and
/// passes the content as an argument). See `scripts/moonmark`.
/// Run from the project root.
fn main {
  // args()[0] is the program path; user arguments start at index 1.
  let args = @env.args()
  let mut show_stats = false
  let mut gfm = false
  let mut highlight = false
  let mut page = false
  let mut bench = false
  let mut lint_only = false
  let mut links_only = false
  let mut toc_only = false
  let mut search_index_only = false
  let mut diff_mode = false
  let mut latex_only = false
  let mut text_only = false
  let mut html_to_md = false
  let mut analyze_only = false
  let mut analyze_json_only = false
  let mut show_help = false
  let mut show_version = false
  let mut deflist = false
  let mut subscript = false
  let mut superscript = false
  let mut extra = false
  let mut math = false
  let mut toml_mode = false
  let mut toml11 = false
  let mut toml_bench = false
  let mut toml_serialize = false
  let mut toml_serialize_bench = false
  let mut json_mode = false
  let mut json_bench = false
  let mut yaml_mode = false
  let mut json_to_toml_mode = false
  let mut toml_to_json_mode = false
  let mut convert_spec : String? = None
  let mut config_check = false
  let mut schema_check = false
  let mut toml_schema_check = false
  let mut schema_format = false
  let mut schema_max_ref_depth : Int32? = None
  let schema_registers = []
  let mut schema_flag_error : String? = None
  let mut bench_mb = false
  let inputs = []
  let mut idx = 0
  let mut bad_flag : String? = None
  // After a `--` separator, every argument is input text, even
  // if it starts with `--` (Markdown often starts with `---`).
  let mut after_dashdash = false
  for arg in args {
    idx += 1
    if idx == 1 {
      continue
    }
    if after_dashdash {
      inputs.push(arg)
      continue
    }
    match arg {
      "--stats" => show_stats = true
      "--gfm" => gfm = true
      "--highlight" => highlight = true
      "--page" => page = true
      "--bench" => bench = true
      "--lint" => lint_only = true
      "--links" => links_only = true
      "--toc" => toc_only = true
      "--search-index" => search_index_only = true
      "--diff" => diff_mode = true
      "--latex" => latex_only = true
      "--text" => text_only = true
      "--html-to-md" => html_to_md = true
      "--analyze" => analyze_only = true
      "--analyze-json" => analyze_json_only = true
      "--deflist" => deflist = true
      "--sub" => subscript = true
      "--sup" => superscript = true
      "--extra" => extra = true
      "--math" => math = true
      "--toml" | "--toml-json" => toml_mode = true
      "--toml11" => {
        toml_mode = true
        toml11 = true
      }
      "--toml-bench" => {
        toml_mode = true
        toml_bench = true
      }
      "--toml-serialize" => {
        toml_mode = true
        toml_serialize = true
      }
      "--toml-serialize-bench" => {
        toml_mode = true
        toml_serialize = true
        toml_serialize_bench = true
      }
      "--json" => json_mode = true
      "--yaml" | "--yaml-json" => yaml_mode = true
      "--json-bench" => {
        json_mode = true
        json_bench = true
      }
      "--json-to-toml" => json_to_toml_mode = true
      "--toml-to-json" => toml_to_json_mode = true
      "--config-check" => config_check = true
      "--schema-check" => schema_check = true
      "--toml-schema-check" => toml_schema_check = true
      "--schema-format" => schema_format = true
      "--bench-mb" => bench_mb = true
      "--help" | "-h" => show_help = true
      "--version" | "-v" => show_version = true
      "--" => after_dashdash = true
      _ =>
        if arg.has_prefix("--schema-max-ref-depth=") {
          match
            parse_cli_int(cli_after_prefix(arg, "--schema-max-ref-depth=")) {
            Some(n) => schema_max_ref_depth = Some(n)
            None =>
              schema_flag_error = Some(
                "error: --schema-max-ref-depth needs a non-negative integer",
              )
          }
        } else if arg.has_prefix("--schema-register=") {
          match split_first_eq(cli_after_prefix(arg, "--schema-register=")) {
            Some((uri, doc)) => schema_registers.push((uri, doc))
            None =>
              schema_flag_error = Some(
                "error: --schema-register needs URI=JSON",
              )
          }
        } else if arg.has_prefix("--convert=") {
          convert_spec = Some(cli_after_prefix(arg, "--convert="))
        } else if arg.has_prefix("--") {
          bad_flag = Some(arg)
        } else {
          inputs.push(arg)
        }
    }
  }
  if show_help {
    println(usage_text())
    return
  }
  if show_version {
    println(
      "moonmark " + @lib.version() + " (CommonMark " + @lib.spec_version() + ")",
    )
    return
  }
  match bad_flag {
    Some(flag) => {
      println("error: unknown flag '" + flag + "'")
      println("")
      println(usage_text())
      return
    }
    None => ()
  }
  if bench_mb {
    // MB-scale documents, generated in process (a 1.2 MB argv
    // exceeds the Linux 128 KB per-argument limit, so the docs
    // cannot be passed in). Same generators as bench_test.mbt.
    let md = mb_markdown()
    let toml_doc = mb_toml()
    let md_ms = @lib.bench_render_ms(md, @lib.commonmark_options(), 10)
    println(
      "bench-mb: CommonMark render of " +
      md.length().to_string() +
      " bytes took " +
      md_ms.to_string() +
      " ms for 10 renders (" +
      (md_ms / 10.0).to_string() +
      " ms each)",
    )
    let v10_ms = @lib.bench_toml_parse_ms(toml_doc, @lib.TomlVersion::V10, 10)
    println(
      "bench-mb: TOML v1.0 parse of " +
      toml_doc.length().to_string() +
      " bytes took " +
      v10_ms.to_string() +
      " ms for 10 parses (" +
      (v10_ms / 10.0).to_string() +
      " ms each)",
    )
    let v11_ms = @lib.bench_toml_parse_ms(toml_doc, @lib.TomlVersion::V11, 10)
    println(
      "bench-mb: TOML v1.1 parse of " +
      toml_doc.length().to_string() +
      " bytes took " +
      v11_ms.to_string() +
      " ms for 10 parses (" +
      (v11_ms / 10.0).to_string() +
      " ms each)",
    )
    match @lib.toml_parse_11(toml_doc) {
      Ok(table) => {
        let ser_ms = @lib.bench_toml_serialize_ms(table, 10)
        println(
          "bench-mb: TOML serialise of " +
          toml_doc.length().to_string() +
          " bytes took " +
          ser_ms.to_string() +
          " ms for 10 serialisations (" +
          (ser_ms / 10.0).to_string() +
          " ms each)",
        )
      }
      Err(msg) => println("error: " + msg)
    }
    let json_doc = mb_json()
    let json_ms = @lib.bench_json_parse_ms(json_doc, 10)
    println(
      "bench-mb: JSON parse of " +
      json_doc.length().to_string() +
      " bytes took " +
      json_ms.to_string() +
      " ms for 10 parses (" +
      (json_ms / 10.0).to_string() +
      " ms each)",
    )
    match @lib.json_parse(json_doc) {
      Ok(v) => {
        let json_ser_ms = @lib.bench_json_serialize_ms(v, 10)
        println(
          "bench-mb: JSON serialise of " +
          json_doc.length().to_string() +
          " bytes took " +
          json_ser_ms.to_string() +
          " ms for 10 serialisations (" +
          (json_ser_ms / 10.0).to_string() +
          " ms each)",
        )
      }
      Err(msg) => println("error: " + msg)
    }
    return
  }
  let mut opts = if extra {
    @lib.extra_options()
  } else if gfm {
    @lib.gfm_options()
  } else {
    @lib.commonmark_options()
  }
  if deflist {
    opts = @lib.with_definition_lists(opts)
  }
  if subscript {
    opts = @lib.with_subscript(opts)
  }
  if superscript {
    opts = @lib.with_superscript(opts)
  }
  if math {
    opts = @lib.with_math(opts)
  }
  if highlight {
    opts = @lib.with_highlight(opts)
  }
  if diff_mode {
    if inputs.length() != 2 {
      println("error: --diff needs exactly two inputs (old and new)")
      println("")
      println(usage_text())
      return
    }
    println(@lib.diff_report_with_options(inputs[0], inputs[1], opts))
    return
  }
  if schema_check || toml_schema_check {
    if inputs.length() != 2 {
      println(
        "error: --schema-check / --toml-schema-check needs exactly two inputs (schema JSON, then the document)",
      )
      println("")
      println(usage_text())
      return
    }
    match schema_flag_error {
      Some(msg) => {
        println(msg)
        return
      }
      None => ()
    }
    // Build the validator options from the schema flags:
    // --schema-format asserts `format`, --schema-max-ref-depth
    // raises the $ref cap, --schema-register fills the
    // external-$ref registry (repeatable).
    let registry = @lib.SchemaRegistry::new()
    let mut register_failed : String? = None
    let mut ri = 0
    while ri < schema_registers.length() {
      let (uri, doc) = schema_registers[ri]
      match registry.register(uri, doc) {
        Ok(_) => ()
        Err(msg) => register_failed = Some(msg)
      }
      ri += 1
    }
    match register_failed {
      Some(msg) => {
        println("error: " + msg)
        return
      }
      None => ()
    }
    let max_depth = match schema_max_ref_depth {
      Some(n) => n
      None => 32
    }
    let options = @lib.SchemaOptions::{
      assert_format: schema_format,
      max_ref_depth: max_depth,
      registry,
    }
    if toml_schema_check {
      let version = if toml11 {
        @lib.TomlVersion::V11
      } else {
        @lib.TomlVersion::V10
      }
      match
        @lib.toml_schema_validate_text_with_options(
          inputs[1],
          inputs[0],
          version,
          options,
        ) {
        Ok(errors) => print_schema_result(errors)
        Err(msg) => println("error: " + msg)
      }
    } else {
      match
        @lib.json_schema_validate_text_with_options(
          inputs[1],
          inputs[0],
          options,
        ) {
        Ok(errors) => print_schema_result(errors)
        Err(msg) => println("error: " + msg)
      }
    }
    return
  }
  let md = if inputs.length() == 0 {
    "# moonmark\n\nA **CommonMark** parser in MoonBit.\n\n" +
    "- spec 0.31.2: 655/655 examples\n- block + inline parsing\n- HTML renderer\n- GFM: tables, strikethrough, task lists, autolinks, footnotes\n\n" +
    "```moonbit\n// moon.pkg: \"yuxuan-fan/moonmark/src\" @moonmark\n@moonmark.render(\"# Hi\")\n```\n\n> Try: `moon run cmd/main -- --gfm \"# Hello\"`\n"
  } else {
    join_inputs(inputs)
  }
  if html_to_md {
    if inputs.length() == 0 {
      println("error: --html-to-md needs an input (HTML text)")
      println("")
      println(usage_text())
      return
    }
    println(@lib.html_to_markdown(md))
    return
  }
  match convert_spec {
    Some(spec) => {
      if inputs.length() == 0 {
        println("error: --convert needs an input (config text)")
        println("")
        println(usage_text())
        return
      }
      let (from, to) = match split_first_colon(spec) {
        Some((f, t)) => (f, t)
        None => ("auto", spec)
      }
      match @lib.config_convert(md, from, to) {
        Ok((_, text)) => println(text)
        Err(msg) => println("error: " + msg)
      }
      return
    }
    None => ()
  }
  if config_check {
    if inputs.length() == 0 || inputs.length() > 2 {
      println(
        "error: --config-check needs one input (config text), " +
        "optionally followed by a JSON Schema",
      )
      println("")
      println(usage_text())
      return
    }
    let schema = if inputs.length() == 2 { Some(inputs[1]) } else { None }
    match @lib.config_validate(inputs[0], "auto", schema) {
      Ok((format, errors)) =>
        if errors.length() == 0 {
          println("valid (" + format.name() + ")")
        } else {
          println("invalid: " + errors.length().to_string() + " error(s)")
          for e in errors {
            println("  " + e)
          }
        }
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if json_to_toml_mode {
    if inputs.length() == 0 {
      println("error: --json-to-toml needs an input (JSON text)")
      println("")
      println(usage_text())
      return
    }
    match @lib.json_to_toml_text(md) {
      // `toml_serialize` already ends with a newline;
      // `println` adds one more, which TOML ignores.
      Ok(toml) => println(toml)
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if toml_to_json_mode {
    if inputs.length() == 0 {
      println("error: --toml-to-json needs an input (TOML text)")
      println("")
      println(usage_text())
      return
    }
    let version = if toml11 {
      @lib.TomlVersion::V11
    } else {
      @lib.TomlVersion::V10
    }
    match @lib.toml_to_json_text(md, version) {
      Ok(json) => println(json)
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if toml_mode {
    if inputs.length() == 0 {
      println("error: --toml needs an input (TOML text)")
      println("")
      println(usage_text())
      return
    }
    let version = if toml11 {
      @lib.TomlVersion::V11
    } else {
      @lib.TomlVersion::V10
    }
    if toml_bench {
      let ms = @lib.bench_toml_parse_ms(md, version, 100)
      match @lib.toml_parse_version(md, version) {
        Ok(table) => println(@lib.toml_table_to_json(table))
        Err(msg) => println("error: " + msg)
      }
      println(
        "bench: 100 TOML parses took " +
        ms.to_string() +
        " ms (" +
        (ms / 100.0).to_string() +
        " ms each)",
      )
      return
    }
    match @lib.toml_parse_version(md, version) {
      Ok(table) =>
        if toml_serialize_bench {
          let ms = @lib.bench_toml_serialize_ms(table, 100)
          println(
            "bench: 100 TOML serialisations took " +
            ms.to_string() +
            " ms (" +
            (ms / 100.0).to_string() +
            " ms each)",
          )
        } else if toml_serialize {
          // `toml_serialize` already ends with a newline;
          // `println` adds one more, which TOML ignores.
          println(@lib.toml_serialize(table))
        } else {
          println(@lib.toml_table_to_json(table))
        }
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if json_mode {
    if inputs.length() == 0 {
      println("error: --json needs an input (JSON text)")
      println("")
      println(usage_text())
      return
    }
    if json_bench {
      let ms = @lib.bench_json_parse_ms(md, 100)
      match @lib.json_parse(md) {
        Ok(v) => println(@lib.json_serialize(v))
        Err(msg) => println("error: " + msg)
      }
      println(
        "bench: 100 JSON parses took " +
        ms.to_string() +
        " ms (" +
        (ms / 100.0).to_string() +
        " ms each)",
      )
      return
    }
    match @lib.json_parse(md) {
      Ok(v) => println(@lib.json_serialize(v))
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if yaml_mode {
    if inputs.length() == 0 {
      println("error: --yaml needs an input (YAML text)")
      println("")
      println(usage_text())
      return
    }
    match @lib.yaml_parse(md) {
      Ok(v) => println(@lib.yaml_to_json(v))
      Err(msg) => println("error: " + msg)
    }
    return
  }
  if latex_only {
    println(@lib.to_latex_with_options(md, opts))
    return
  }
  if text_only {
    println(@lib.to_plain_text_with_options(md, opts))
    return
  }
  if analyze_only {
    println(@lib.analyze_report(@lib.analyze_document_with_options(md, opts)))
    return
  }
  if analyze_json_only {
    println(
      @lib.analyze_report_json(@lib.analyze_document_with_options(md, opts)),
    )
    return
  }
  if lint_only {
    println(@lib.lint_report_with_options(md, opts))
    return
  }
  if links_only {
    // The report already ends with a newline; println adds one
    // more, which the --check-links wrapper skips as an empty line.
    println(@lib.http_links_report(md))
    return
  }
  if toc_only {
    println(@lib.render_toc_markdown(@lib.table_of_contents(md)))
    return
  }
  if search_index_only {
    println(@lib.render_search_index_json(@lib.search_index(md)))
    return
  }
  if bench {
    let ms = @lib.bench_render_ms(md, opts, 100)
    let (html, _) = @lib.render_with_options_and_stats(md, opts)
    println(html)
    println(
      "bench: 100 renders took " +
      ms.to_string() +
      " ms (" +
      (ms / 100.0).to_string() +
      " ms each)",
    )
    return
  }
  if page {
    println(@lib.render_page_with_options(md, "", opts))
    return
  }
  let (html, stats) = @lib.render_with_options_and_stats(md, opts)
  println(html)
  if show_stats {
    println(
      "--- stats: blocks=" +
      stats.blocks.to_string() +
      " headings=" +
      stats.headings.to_string() +
      " links=" +
      stats.links.to_string() +
      " images=" +
      stats.images.to_string() +
      " code_blocks=" +
      stats.code_blocks.to_string() +
      " list_items=" +
      stats.list_items.to_string() +
      " tables=" +
      stats.tables.to_string(),
    )
  }
}

///|
/// The MB-scale Markdown benchmark document (same generator as
/// `bench_test.mbt` `large_document(15000)`: ~1.2 MB).
fn mb_markdown() -> String {
  let sb = StringBuilder()
  sb.write_string("# Benchmark document\n\n")
  let mut i = 0
  while i < 15000 {
    sb.write_string(
      "Paragraph " +
      i.to_string() +
      " with *emphasis*, a [link](https://example.com/" +
      i.to_string() +
      ") and `code`.\n\n",
    )
    i += 1
  }
  sb.to_string()
}

///|
/// The MB-scale TOML benchmark document (same generator as
/// `bench_test.mbt` `large_toml_document(8000)`: ~1.2 MB).
fn mb_toml() -> String {
  let sb = StringBuilder()
  sb.write_string("# Benchmark TOML document\n\n")
  let mut i = 0
  while i < 8000 {
    sb.write_string("[section" + i.to_string() + "]\n")
    sb.write_string("name = \"item " + i.to_string() + "\"\n")
    sb.write_string("count = " + i.to_string() + "\n")
    sb.write_string("ratio = 3.14\n")
    sb.write_string("enabled = true\n")
    sb.write_string("tags = [\"a\", \"b\", \"c\"]\n")
    sb.write_string("point = { x = 1, y = 2 }\n")
    sb.write_string("created = 1979-05-27T07:32:00Z\n\n")
    i += 1
  }
  sb.to_string()
}

///|
/// The MB-scale JSON benchmark document (same generator as
/// `json_fuzz_test.mbt` `large_json_document(20000)`: ~1.6 MB).
fn mb_json() -> String {
  let sb = StringBuilder()
  sb.write_string("{\"items\": [")
  let mut i = 0
  while i < 20000 {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(
      "{\"id\": " +
      i.to_string() +
      ", \"name\": \"item " +
      i.to_string() +
      "\", \"score\": 1.5, \"ok\": true, \"tags\": [\"a\", \"b\"]}",
    )
    i += 1
  }
  sb.write_string("], \"total\": 20000}")
  sb.to_string()
}

///|
/// Join several positional arguments into one document, separated
/// by a blank line (so each argument stays its own paragraph).

///|
/// Print a schema-validation result: `valid` when there are
/// no errors, otherwise `invalid: N error(s)` followed by
/// one error per line.
fn print_schema_result(errors : Array[String]) -> Unit {
  if errors.length() == 0 {
    println("valid")
  } else {
    println("invalid: " + errors.length().to_string() + " error(s)")
    for e in errors {
      println("  " + e)
    }
  }
}

///|
/// The part of `arg` after `prefix` (the caller checked the
/// prefix first).
fn cli_after_prefix(arg : String, prefix : String) -> String {
  let chars = arg.to_array()
  @lib.chars_to_string(
    @lib.sub_chars(chars, prefix.to_array().length(), chars.length()),
  )
}

///|
/// Parse a non-negative integer (digits only, at most
/// 1000000); `None` for anything else.
fn parse_cli_int(text : String) -> Int32? {
  let chars = text.to_array()
  if chars.length() == 0 {
    return None
  }
  let mut v = 0
  for c in chars {
    if c < '0' || c > '9' {
      return None
    }
    v = v * 10 + (c.to_int() - '0'.to_int())
    if v > 1000000 {
      return None
    }
  }
  Some(v)
}

///|
/// Split `text` at its first `=` into `(before, after)`;
/// `None` when there is no `=`.
fn split_first_eq(text : String) -> (String, String)? {
  let chars = text.to_array()
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '=' {
      return Some(
        (
          @lib.chars_to_string(@lib.sub_chars(chars, 0, i)),
          @lib.chars_to_string(@lib.sub_chars(chars, i + 1, chars.length())),
        ),
      )
    }
    i += 1
  }
  None
}

///|
/// Split `s` at its first `:` into (before, after); `None`
/// when there is no colon. Used by `--convert=FROM:TO`.
fn split_first_colon(s : String) -> (String, String)? {
  let chars = s.to_array()
  let mut i = 0
  while i < chars.length() {
    if chars[i] == ':' {
      return Some(
        (
          @lib.chars_to_string(@lib.sub_chars(chars, 0, i)),
          @lib.chars_to_string(@lib.sub_chars(chars, i + 1, chars.length())),
        ),
      )
    }
    i += 1
  }
  None
}

///|
fn join_inputs(inputs : Array[String]) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < inputs.length() {
    if i > 0 {
      sb.write_string("\n\n")
    }
    sb.write_string(inputs[i])
    i += 1
  }
  sb.to_string()
}

///|
fn usage_text() -> String {
  "moonmark " +
  @lib.version() +
  " — CommonMark " +
  @lib.spec_version() +
  " parser and HTML renderer\n" +
  "\n" +
  "Usage:\n" +
  "  moon run cmd/main -- [flags] [INPUT ...]\n" +
  "\n" +
  "Flags:\n" +
  "  --gfm        enable GFM extensions (tables, strikethrough,\n" +
  "               task lists, extended autolinks, footnotes)\n" +
  "  --stats      print document statistics after the HTML\n" +
  "  --page       wrap the output in a full HTML document\n" +
  "  --bench      time 100 renders and print the result\n" +
  "  --bench-mb   time MB-scale renders/parses (docs are\n" +
  "               generated in process; a 1.2 MB argv would\n" +
  "               exceed the OS per-argument limit)\n" +
  "  --lint       lint the input instead of rendering it\n" +
  "  --highlight  syntax-highlight fenced code blocks\n" +
  "               (MoonBit, JavaScript, Python, Go, Rust,\n" +
  "               Java, CSS, HTML)\n" +
  "  --links      list http(s) links as line<TAB>url (for the\n" +
  "               --check-links wrapper, which curls them)\n" +
  "  --toc        print the table of contents (Markdown list)\n" +
  "  --search-index  print the heading search index (JSON)\n" +
  "  --diff       diff two inputs (old, new) with word-level\n" +
  "               detail inside changed blocks: '+ ' added,\n" +
  "               '- ' removed, '~ ' changed, '  ' unchanged\n" +
  "  --latex      export to LaTeX instead of rendering HTML\n" +
  "  --text       export to plain text instead of HTML\n" +
  "  --html-to-md convert the input from HTML to Markdown\n" +
  "               instead of rendering Markdown to HTML\n" +
  "  --analyze    print outline + reading statistics instead\n" +
  "               of rendering (word count, reading time,\n" +
  "               heading levels, heading-structure issues)\n" +
  "  --analyze-json  same analysis, as JSON\n" +
  "  --deflist    enable definition lists (Term / ': def')\n" +
  "  --sup        enable superscript (x^2^)\n" +
  "  --sub        enable subscript (H~2~O; only when\n" +
  "               strikethrough is off, so not with --gfm)\n" +
  "  --extra      GFM + definition lists + superscript\n" +
  "  --toml       parse the input as TOML (v1.0) and print it\n" +
  "               as normalized JSON; on error print 'error: ...'\n" +
  "  --toml-json  same as --toml (explicit)\n" +
  "  --toml11     parse the input as TOML v1.1 instead of v1.0\n" +
  "               (\\e / \\xHH escapes, optional seconds,\n" +
  "               multi-line inline tables); combine with --toml\n" +
  "  --toml-bench time 100 TOML parses and print the result\n" +
  "               (combine with --toml11 for v1.1)\n" +
  "  --toml-serialize  parse the input as TOML and print it\n" +
  "               back as normalised TOML (sorted keys,\n" +
  "               canonical layout; combine with --toml11)\n" +
  "  --toml-serialize-bench  time 100 TOML serialisations\n" +
  "               (combine with --toml11)\n" +
  "  --json-to-toml  convert the input from JSON to TOML and\n" +
  "               print normalised TOML; JSON null has no TOML\n" +
  "               spelling, so it is an error naming the key\n" +
  "  --toml-to-json  convert the input from TOML to plain JSON\n" +
  "               and print compact JSON (sorted keys; combine\n" +
  "               with --toml11 for v1.1; TOML inf/nan are\n" +
  "               an error, datetimes become strings)\n" +
  "  --convert=TO convert a config to TO (json/toml/yaml),\n" +
  "               auto-detecting the input format;\n" +
  "               --convert=FROM:TO names it explicitly\n" +
  "  --config-check  validate a config's syntax\n" +
  "               (auto-detected); a second input is a\n" +
  "               JSON Schema to validate against\n" +
  "  --yaml       parse the input as YAML 1.2 (block/flow\n" +
  "               collections, block scalars, tags and\n" +
  "               %TAG directives, anchors/aliases,\n" +
  "               multi-document streams)\n" +
  "               and print it as normalized JSON; on error\n" +
  "               print 'error: ...'\n" +
  "  --yaml-json  same as --yaml (explicit)\n" +
  "  --schema-check  validate the second input (a JSON document)\n" +
  "               against the first input (a JSON Schema); prints\n" +
  "               'valid' or one error per line with JSON paths\n" +
  "  --toml-schema-check  same, but the second input is TOML\n" +
  "               (combine with --toml11 for v1.1); the TOML is\n" +
  "               converted to JSON first, so datetimes count\n" +
  "               as strings\n" +
  "  --schema-format  with --schema-check: assert `format`\n" +
  "               too (off by default: format is an annotation)\n" +
  "  --schema-max-ref-depth=N  with --schema-check: cap $ref /\n" +
  "               $dynamicRef follows (default 32)\n" +
  "  --schema-register=URI=JSON  with --schema-check: register\n" +
  "               an external schema document for $ref\n" +
  "               (repeatable; unregistered externals are an error)\n" +
  "  --help, -h   print this help\n" +
  "  --version, -v  print the version\n" +
  "\n" +
  "Each INPUT is rendered as Markdown; several inputs are joined\n" +
  "with a blank line. For files, use scripts/moonmark:\n" +
  "  sh scripts/moonmark --gfm notes.md > notes.html\n"
}
