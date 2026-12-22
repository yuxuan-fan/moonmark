///|
/// Types from the core and config packages, imported
/// unqualified for use across this package. They remain
/// defined in (and documented with) their home packages;
/// this is not a re-export.
using @core {
  type Block,
  type Inline,
  type LinkRef,
  type LintIssue,
  type Options,
  type TocEntry,
}

///|
using @config {type JsonValue}
