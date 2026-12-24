# moonmark GitHub Action

Lint Markdown, check relative links and heading jumps in CI.
When problems are found, the log ends with a link to report a
false positive with a minimal example.

```yaml
- uses: actions/checkout@v4
- uses: yuxuan-fan/moonmark@v0.36.2
  with:
    paths: docs README.md
    fail-on: any   # any | lint | links | headings | never
```
