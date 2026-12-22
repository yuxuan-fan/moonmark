///|
/// Unicode punctuation and symbol ranges (general categories P and
/// S), generated from the Unicode database. ASCII punctuation is
/// handled by `Char::is_ascii_punctuation` instead. Used by
/// `is_punct` for emphasis flanking and related rules, where the
/// CommonMark reference treats P and S as punctuation.
/// Copyright © 1991-2026 Unicode, Inc.; Unicode License v3.
/// See THIRD_PARTY_NOTICES.md. The ranges are stored as a
/// packed string (delta/varint encoding,
/// `scripts/packed_table.mjs`) and decoded at load by
/// `src/internal/packed.mbt`; tuple literals made the JS
/// bundle several times larger.
let punct_ranges : Array[(Int32, Int32)] = @internal.decode_packed_ranges(
  "ox*###%$!#$$!%!9!A!s0%./'(#!#2oK!*!'##!oD!ob!pQ'K#$$P!#!$!$!N#3+-!#$m%o<!+!,!5##/pc%&#R0" +
  "A!K!pU#,!oW#(##!oN!oO#oT!oX)oR!)!&!pD!K!oP!m!1!,#o|8$'6!#!#!#%j!Z)#'#.oE'o$#o1!to*I+o<!t" +
  "w#N#o$$j#ot$#%F,qS!%#ooC@#oV(#'p&2+,oS%^&a#c)-!v;!#$-$/$/$/#39*P=&-&3Bb##%##,!#$''#!#!#!" +
  "&!-#&&'%#!]#&uD;,o'o#8u#@xz$A#o>p`'0%##oF!ofP#OD;#o..pO<-'%%:1!'#'$o1#%!o0!ok#&+BE>@-?*!" +
  "1A,H1q^{]ob|#N&XY#q+$o9!,!oI'*8+#o=#ot%,%]%o,#J$#!S#Q!o7.2#oR%9$o:#2#o?!0#oU!|#9`!o_2r=3" +
  "oU!N%2+8D#4#%ol0,(<'<,oP(#(/#p}$V*[2$$#.%!QNre!R!ra!v9!A#o}!A!q.*H!k!I(e(o/%vc!o~&N%p7(o" +
  "C##%oT%R#o%%&!/!#$o.'oA!rd&,##!o>!pu8o?$>.o!!oX%pv!q&$or!o2)o)$#&o3+qU&L#u3#m.o[>/!zR&{5" +
  ".#|![v#o[!d*&#wG%qf!|#2`!$!{I2oI_pp,H$^'$8#)?&_7d%!p4o,wa!;!A!;!A!;!A!;!A!;!_sfY%T)#/#({" +
  "'~!rr!{&u#wB!%!oS!s'#q,M&o9.0$0#0#F9owZ>/M&*)#0'oqxr&2%.%oL&o4(-&!1-&Y*+(I*?$#o$qr./$.%*" +
  ")O#(*/&*)*)oi#X",
)

///|
/// True when `c` is a Unicode punctuation or symbol character
/// (categories P or S), or ASCII punctuation.
pub fn is_punct(c : Char) -> Bool {
  if c.is_ascii_punctuation() {
    return true
  }
  let cp = c.to_int()
  if cp < 128 {
    // ASCII non-punctuation is never in the ranges below.
    return false
  }
  // Binary search over the sorted ranges.
  let mut lo = 0
  let mut hi = punct_ranges.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e) = punct_ranges[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return true
    }
  }
  false
}
