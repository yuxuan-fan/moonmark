///|
/// Dead-link detection: link extraction (pure) and status
/// classification against fake statuses. No test here touches
/// the network; the live check lives in `scripts/moonmark
/// --check-links`.

///|
test "collect http links finds every form" {
  let md = "[a](https://example.com/a) and ![img](http://img.test/x.png)\n" +
    "\n" +
    "<https://angle.test/> and bare https://bare.test/p and www.www.test/q\n" +
    "\n" +
    "[ref][r]\n" +
    "\n" +
    "[r]: https://def.test/d\n" +
    "\n" +
    "[mail](mailto:a@b.c) [ftp](ftp://f.test) [rel](/local) [anchor](#top)\n"
  let links = @moonmark.collect_http_links(md)
  let urls = links.map(fn(l) { l.url })
  assert_eq(urls.length(), 6)
  assert_eq(urls[0], "https://example.com/a")
  assert_eq(urls[1], "http://img.test/x.png")
  assert_eq(urls[2], "https://angle.test/")
  assert_eq(urls[3], "https://bare.test/p")
  assert_eq(urls[4], "http://www.www.test/q")
  assert_eq(urls[5], "https://def.test/d")
  assert_eq(links[0].line, 1)
  assert_eq(links[2].line, 3)
  assert_eq(links[5].line, 7)
}

///|
test "collect http links dedups and skips code" {
  let md = "[a](https://dup.test/x) [b](https://dup.test/x)\n" +
    "\n" +
    "```\n" +
    "[hidden](https://hidden.test/)\n" +
    "```\n" +
    "\n" +
    "inline `[code](https://code.test/)` and https://code.test/again\n"
  let links = @moonmark.collect_http_links(md)
  let urls = links.map(fn(l) { l.url })
  assert_eq(urls, ["https://dup.test/x", "https://code.test/again"])
}

///|
test "link status labels" {
  assert_eq(@moonmark.link_status_label(200), "ok")
  assert_eq(@moonmark.link_status_label(204), "ok")
  assert_eq(@moonmark.link_status_label(301), "redirect")
  assert_eq(@moonmark.link_status_label(308), "redirect")
  assert_eq(@moonmark.link_status_label(404), "broken")
  assert_eq(@moonmark.link_status_label(500), "broken")
  assert_eq(@moonmark.link_status_label(0), "unknown")
  assert_eq(@moonmark.link_status_label(999), "unknown")
}

///|
test "check links with fake statuses" {
  let md = "[ok](https://ok.test/) [gone](https://gone.test/) " +
    "[moved](https://moved.test/) [unchecked](https://unchecked.test/)\n"
  let statuses = Map([])
  statuses.set("https://ok.test/", 200)
  statuses.set("https://gone.test/", 404)
  statuses.set("https://moved.test/", 301)
  statuses.set("https://unchecked.test/", 0)
  let issues = @moonmark.check_links_with_statuses(md, statuses)
  assert_eq(issues.length(), 2)
  assert_eq(issues[0].rule, "dead-link")
  assert_eq(issues[0].line, 1)
  assert_true(issues[0].message.contains("404"))
  assert_eq(issues[1].rule, "link-redirect")
  assert_true(issues[1].message.contains("301"))
}

///|
test "check links skips links with no status entry" {
  let md = "[a](https://a.test/) [b](https://b.test/)\n"
  let statuses = Map([])
  statuses.set("https://a.test/", 200)
  // No entry for b.test at all: no issue, no crash.
  assert_eq(@moonmark.check_links_with_statuses(md, statuses).length(), 0)
}

///|
test "link check report counts" {
  let md = "[ok](https://ok.test/) [gone](https://gone.test/) [nope](https://nope.test/)\n"
  let statuses = Map([])
  statuses.set("https://ok.test/", 200)
  statuses.set("https://gone.test/", 500)
  let report = @moonmark.link_check_report(md, statuses)
  assert_true(report.contains("2 checked, 1 dead, 0 redirect(s), 1 unchecked"))
  assert_true(report.contains("[dead-link]"))
  assert_true(report.contains("HTTP 500"))
}

///|
test "link check report with no links" {
  let report = @moonmark.link_check_report("# No links here\n", Map([]))
  assert_true(report.contains("no http(s) links found"))
}

///|
test "http links report is line-tab-url" {
  let md = "text\n\n[a](https://a.test/1)\n"
  assert_eq(@moonmark.http_links_report(md), "3\thttps://a.test/1\n")
}
