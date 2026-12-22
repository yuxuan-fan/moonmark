///|
/// Packed data-table decoding. The large Unicode and entity
/// tables (`src/regex/unicode_props.mbt`,
/// `src/regex/case_fold.mbt`,
/// `src/regex/unicode_string_props.mbt`,
/// `src/core/entities.mbt`, `src/core/punct.mbt`) are stored
/// as packed strings and decoded once at load into the same
/// arrays the old tuple literals built. Tuple literals made
/// the JS backend emit a constructor call per entry, so the
/// tables dominated the browser/npm bundles; a packed string
/// is a fraction of the size in both the JS and wasm-gc
/// builds. The encoder is `scripts/packed_table.mjs` (used by
/// the table generators); keep the format in sync with it.
///
/// Format: symbols are printable ASCII (33..126) except `"`
/// and `\` — 92 symbols, valued by alphabet index. Unsigned
/// integers are tiered varints: below 76 one symbol, below
/// 1180 two, then marker symbols 88..91 introduce 2..5
/// base-92 digits with the tier bases 1180, 9644, 788332 and
/// 72427628. Signed values are zigzag-coded. Each table shape
/// delta-codes its entries (see the `decode_packed_*`
/// functions) and runs to the end of the string, so no entry
/// count is stored.

///|
priv struct PackedReader {
  chars : Array[Char]
  mut pos : Int32
}

///|
fn PackedReader::symbol(self : PackedReader) -> Int32 {
  let code = self.chars[self.pos].to_int()
  self.pos += 1
  let mut value = code - 33
  if code > 34 {
    value -= 1
  }
  if code > 92 {
    value -= 1
  }
  value
}

///|
fn PackedReader::digits(self : PackedReader, count : Int32) -> Int32 {
  let mut acc = 0
  let mut i = 0
  while i < count {
    acc = acc * 92 + self.symbol()
    i += 1
  }
  acc
}

///|
fn PackedReader::varint(self : PackedReader) -> Int32 {
  let s = self.symbol()
  if s < 76 {
    s
  } else if s < 88 {
    76 + (s - 76) * 92 + self.symbol()
  } else if s == 88 {
    1180 + self.digits(2)
  } else if s == 89 {
    9644 + self.digits(3)
  } else if s == 90 {
    788332 + self.digits(4)
  } else {
    72427628 + self.digits(5)
  }
}

///|
fn PackedReader::zigzag(self : PackedReader) -> Int32 {
  let v = self.varint()
  if v % 2 == 0 {
    v / 2
  } else {
    -(v + 1) / 2
  }
}

///|
fn PackedReader::take(self : PackedReader, count : Int32) -> Array[Char] {
  let out = []
  let mut i = 0
  while i < count {
    out.push(self.chars[self.pos])
    self.pos += 1
    i += 1
  }
  out
}

///|
fn packed_reader(packed : String) -> PackedReader {
  PackedReader::{ chars: packed.to_array(), pos: 0, }
}

///|
/// Sorted disjoint `(start, end)` ranges: each entry is the
/// gap from the previous end and the range length.
pub fn decode_packed_ranges(packed : String) -> Array[(Int32, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_end = -1
  while reader.pos < reader.chars.length() {
    let start = prev_end + 1 + reader.varint()
    let end = start + reader.varint()
    out.push((start, end))
    prev_end = end
  }
  out
}

///|
/// Sorted disjoint ranges with a signed third value (a mask,
/// an index, a delta): gap, length, zigzag(third).
pub fn decode_packed_triples(packed : String) -> Array[(Int32, Int32, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_end = -1
  while reader.pos < reader.chars.length() {
    let start = prev_end + 1 + reader.varint()
    let end = start + reader.varint()
    out.push((start, end, reader.zigzag()))
    prev_end = end
  }
  out
}

///|
/// Sorted disjoint ranges tagged with a name: gap, length,
/// and the tag's index into `tags`.
pub fn decode_packed_tagged_ranges(
  packed : String,
  tags : Array[String],
) -> Array[(Int32, Int32, String)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_end = -1
  while reader.pos < reader.chars.length() {
    let start = prev_end + 1 + reader.varint()
    let end = start + reader.varint()
    out.push((start, end, tags[reader.varint()]))
    prev_end = end
  }
  out
}

///|
/// `(a, b)` pairs with `a` non-decreasing: `a` as a delta
/// from the previous `a`, `b` as zigzag(`b - a`).
pub fn decode_packed_pairs(packed : String) -> Array[(Int32, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_a = 0
  while reader.pos < reader.chars.length() {
    let a = prev_a + reader.varint()
    out.push((a, a + reader.zigzag()))
    prev_a = a
  }
  out
}

///|
/// `(a, b)` pairs with `a` non-decreasing and `b` close to
/// the previous `b`: delta `a`, zigzag(`b - prev_b`).
pub fn decode_packed_pairs_prev_b(packed : String) -> Array[(Int32, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_a = 0
  let mut prev_b = 0
  while reader.pos < reader.chars.length() {
    let a = prev_a + reader.varint()
    let b = prev_b + reader.zigzag()
    out.push((a, b))
    prev_a = a
    prev_b = b
  }
  out
}

///|
/// `(a, b)` pairs in any order (ranges grouped by owner, so
/// `a` jumps back between groups): zigzag(`a - prev_a`),
/// zigzag(`b - a`).
pub fn decode_packed_pairs_any(packed : String) -> Array[(Int32, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev_a = 0
  while reader.pos < reader.chars.length() {
    let a = prev_a + reader.zigzag()
    out.push((a, a + reader.zigzag()))
    prev_a = a
  }
  out
}

///|
/// Plain integers: zigzag delta from the previous value.
pub fn decode_packed_ints(packed : String) -> Array[Int32] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev = 0
  while reader.pos < reader.chars.length() {
    prev += reader.zigzag()
    out.push(prev)
  }
  out
}

///|
/// Lists of integers: a length, then that many zigzag
/// deltas (reset for each list).
pub fn decode_packed_int_lists(packed : String) -> Array[Array[Int32]] {
  let reader = packed_reader(packed)
  let out = []
  while reader.pos < reader.chars.length() {
    let count = reader.varint()
    let list = []
    let mut prev = 0
    let mut i = 0
    while i < count {
      prev += reader.zigzag()
      list.push(prev)
      i += 1
    }
    out.push(list)
  }
  out
}

///|
/// Front-coded `(name, value)` pairs sorted by name: the
/// prefix shared with the previous name (length, then the
/// remaining suffix characters), then the value as a length
/// and its raw characters. The entity table's shape.
pub fn decode_packed_entities(packed : String) -> Array[(String, String)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev : Array[Char] = []
  while reader.pos < reader.chars.length() {
    let shared = reader.varint()
    let suffix = reader.take(reader.varint())
    let name = []
    let mut i = 0
    while i < shared {
      name.push(prev[i])
      i += 1
    }
    for c in suffix {
      name.push(c)
    }
    let value = reader.take(reader.varint())
    out.push((String::from_array(name), String::from_array(value)))
    prev = name
  }
  out
}

///|
/// Front-coded `(name, int)` pairs sorted by name: shared
/// prefix, suffix characters, then the integer as a varint.
pub fn decode_packed_named_ints(packed : String) -> Array[(String, Int32)] {
  let reader = packed_reader(packed)
  let out = []
  let mut prev : Array[Char] = []
  while reader.pos < reader.chars.length() {
    let shared = reader.varint()
    let suffix = reader.take(reader.varint())
    let name = []
    let mut i = 0
    while i < shared {
      name.push(prev[i])
      i += 1
    }
    for c in suffix {
      name.push(c)
    }
    out.push((String::from_array(name), reader.varint()))
    prev = name
  }
  out
}
