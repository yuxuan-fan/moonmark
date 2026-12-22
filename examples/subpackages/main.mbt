///|
/// Subpackage example: import only the pieces you need.
///
/// The library is split into subpackages under `src/` —
/// `core` (Markdown), `config` (JSON/TOML/YAML + JSON
/// Schema), `regex` (the regex engine) and `site`
/// (documentation-site generation). Importing one does not
/// pull in the others (except `site`, which builds on
/// `core` + `config`, and `config`, which uses `regex` for
/// schema `pattern` checks). The top-level package
/// `yuxuan-fan/moonmark/src` still re-exports everything,
/// so older code keeps working unchanged.
///
/// Run: `moon run examples/subpackages`
fn main {
  // core only: Markdown -> HTML, plus the AST.
  println(@core.render("# Hello from core"))
  let (blocks, _) = @core.parse("# Title\n\nbody\n")
  println(
    "first block is a heading: \{blocks[0] is @core.Block::Heading(_, _)}",
  )

  // config only: TOML -> JSON value -> JSON text.
  match @config.toml_parse("title = \"demo\"\ncount = 3\n") {
    Ok(table) => println(@config.toml_table_to_json(table))
    Err(e) => println("toml error: \{e}")
  }

  // regex only: ECMA-262 pattern search.
  match @regex.regex_search("^\\p{Letter}+$", "héllo") {
    Ok(matched) => println("regex matched: \{matched}")
    Err(e) => println("regex error: \{e}")
  }

  // site: build a one-page documentation site in memory.
  let pages : Array[@site.DocPage] = [
    { slug: "index", section: "Guide", order: 1, markdown: "# Home\n", },
  ]
  let files = @site.generate_doc_site(
    pages,
    @site.doc_site_config("Demo", "https://example.com"),
  )
  println("site files: \{files.length()}")
}
