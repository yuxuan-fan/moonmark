# moonmark GitHub Action

Lint Markdown, check relative links and heading jumps in CI.

```yaml
- uses: actions/checkout@v4
- uses: yuxuan-fan/moonmark@v0.36.1
  with:
    paths: docs README.md
    fail-on: any   # any | lint | links | headings | never
```
