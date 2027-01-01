///|
/// YAML key source locations.

///|
fn loc_paths(input : String) -> Array[String] {
  match @moonmark.yaml_key_locations(input) {
    Ok(locs) =>
      locs.map(fn(l) {
        l.path + "@" + l.line.to_string() + ":" + l.column.to_string()
      })
    Err(e) => ["ERR: " + e]
  }
}

///|
test "yaml locations: nested mapping" {
  assert_eq(
    loc_paths(
      "apiVersion: v1\nkind: Service\nmetadata:\n  name: web\n  labels:\n    app: web\n",
    ),
    [
      "apiVersion@1:1", "kind@2:1", "metadata@3:1", "metadata.name@4:3", "metadata.labels@5:3",
      "metadata.labels.app@6:5",
    ],
  )
}

///|
test "yaml locations: sequence of mappings" {
  assert_eq(
    loc_paths(
      "spec:\n  containers:\n    - name: nginx\n      image: nginx:1.25\n    - name: sidecar\n      image: example/sidecar:1.4.2\n",
    ),
    [
      "spec@1:1", "spec.containers@2:3", "spec.containers[0].name@3:7", "spec.containers[0].image@4:7",
      "spec.containers[1].name@5:7", "spec.containers[1].image@6:7",
    ],
  )
}

///|
test "yaml locations: indentless sequence and multi-document" {
  assert_eq(
    loc_paths(
      "items:\n- name: a\n---\nkind: Service\nspec:\n  selector:\n    app: web\n",
    ),
    [
      "items@1:1", "items[0].name@2:3", "kind@4:1", "spec@5:1", "spec.selector@6:3",
      "spec.selector.app@7:5",
    ],
  )
}

///|
test "yaml locations: block scalar content is not keys" {
  assert_eq(
    loc_paths(
      "data:\n  script: |\n    echo hello: world\n    key: not-a-key\n  other: 1\n",
    ),
    ["data@1:1", "data.script@2:3", "data.other@5:3"],
  )
}

///|
test "yaml locations: quoted keys, comments, urls" {
  assert_eq(
    loc_paths("\"weird key\": 1 # comment\nurl: https://example.com:8080/x\n"),
    ["weird key@1:1", "url@2:1"],
  )
}

///|
test "yaml locations: invalid yaml returns parser error" {
  match @moonmark.yaml_key_locations("a: [1,\n") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "yaml locations: document index" {
  match @moonmark.yaml_key_locations("a: 1\n---\nb: 2\n") {
    Ok(locs) => {
      assert_eq(locs.length(), 2)
      assert_eq(locs[0].document, 0)
      assert_eq(locs[1].document, 1)
      assert_eq(locs[1].key, "b")
    }
    Err(_) => assert_true(false)
  }
}

///|
test "yaml locations: duplicates, merge key, blank and date values" {
  // Every duplicate occurrence is reported; `<<` is
  // reported literally, merged keys are not expanded.
  assert_eq(loc_paths("a: 1\na: 2\n"), ["a@1:1", "a@2:1"])
  assert_eq(loc_paths("base: &b\n  x: 1\nderived:\n  <<: *b\n  y: 2\n"), [
    "base@1:1", "base.x@2:3", "derived@3:1", "derived.<<@4:3", "derived.y@5:3",
  ])
  assert_eq(loc_paths("blank:\nquoted: ''\ndate: 2026-12-30\n"), [
    "blank@1:1", "quoted@2:1", "date@3:1",
  ])
}

///|
test "yaml locations: nested sequences" {
  assert_eq(loc_paths("- - name: a\n  - name: b\n- - name: c\n"), [
    "[0][0].name@1:5", "[0][1].name@2:5", "[1][0].name@3:5",
  ])
  assert_eq(loc_paths("matrix:\n  - - name: a\n  - - name: b\n"), [
    "matrix@1:1", "matrix[0][0].name@2:7", "matrix[1][0].name@3:7",
  ])
}

///|
test "yaml locations: multi-line quoted scalar content is not keys" {
  assert_eq(loc_paths("multi: \"line1\n  line2: notkey\"\nafter: 1\n"), [
    "multi@1:1", "after@3:1",
  ])
  assert_eq(loc_paths("multi: 'it''s\n  still: notkey'\nafter: 1\n"), [
    "multi@1:1", "after@3:1",
  ])
  assert_eq(loc_paths("anchored: &a \"line1\n  line2: notkey\"\nafter: 1\n"), [
    "anchored@1:1", "after@3:1",
  ])
  // An apostrophe inside a plain scalar opens nothing.
  assert_eq(loc_paths("note: it's fine\nafter: 1\n"), ["note@1:1", "after@2:1"])
}

///|
test "yaml locations: tab after colon still reports the key" {
  // A tab is separation space after `:`; the duplicate
  // must be reported at its own line, not dropped.
  assert_eq(
    loc_paths("title: Test\nvisibility: private\nvisibility:\tpublic\n"),
    ["title@1:1", "visibility@2:1", "visibility@3:1"],
  )
  assert_eq(loc_paths("\"a\":\t1\n'b':\t2\n"), ["a@1:1", "b@2:1"])
  assert_eq(loc_paths("- name:\tx\n- name: y\n"), [
    "[0].name@1:3", "[1].name@2:3",
  ])
}

///|
test "yaml locations: quoted keys are reported decoded" {
  // Escapes in a double-quoted key and the doubled quote
  // in a single-quoted key decode to the parsed key.
  assert_eq(
    loc_paths(
      "visibility: private\n\"vis\\u0069bility\": public\n\"vis\\x69bility\": public\n",
    ),
    ["visibility@1:1", "visibility@2:1", "visibility@3:1"],
  )
  assert_eq(loc_paths("'it''s': 1\n\"a\\\"b\": 2\n"), ["it's@1:1", "a\"b@2:1"])
  assert_eq(loc_paths("m: {\"vis\\u0069bility\": public}\n"), [
    "m@1:1", "m.visibility@1:5",
  ])
}
