var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function _M0TPC28internal7strconv9FloatInfo(param0, param1, param2) {
  this.mantissa_bits = param0;
  this.exponent_bits = param1;
  this.bias = param2;
}
function _M0TPB5ArrayGUiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
function _M0TPB6Hasher(param0) {
  this.acc = param0;
}
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
var _M0FPB21int64__to__string__js = (num, radix) => BigInt.asIntN(64, num).toString(radix);
function _M0TPB4IterGUsRPC14json4JsonEE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB4IterGcE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function $makebytes(a, b) {
  const arr = new Uint8Array(a);
  if (b !== 0) {
    arr.fill(b);
  }
  return arr;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
var _M0FPB13js__index__of = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var _M0FPB13js__substring = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var _M0FPB22js__code__unit__string = (c) => String.fromCharCode(c);
function _M0TPB5ArrayGcE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB4IterGRPC16string10StringViewE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB8MutLocalGORPC16string10StringViewE(param0) {
  this.val = param0;
}
function $compare_int(a, b) {
  return (a >= b) - (a <= b);
}
function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGUcibEiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsbE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPC14json4JsonE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGUcibEiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsbE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9TomlValueE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark7LinkRefE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGssEE(param0) {
  this.val = param0;
}
function _M0TPB12MutArrayViewGsE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGuRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGuRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGlRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGlRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGiRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGdRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGdRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPC28internal7strconv6Number(param0, param1, param2, param3) {
  this.exponent = param0;
  this.mantissa = param1;
  this.negative = param2;
  this.many_digits = param3;
}
function _M0DTPC16result6ResultGdRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPC15error5ErrorE2Ok.prototype.$tag = 1;
function $i64_clz(a) {
  a = BigInt.asUintN(64, a);
  if (a === 0n) return 64;
  const hi = Number(a >> 32n);
  if (hi !== 0) {
    return Math.clz32(hi);
  }
  return 32 + Math.clz32(Number(a & 0xffffffffn));
}
function _M0DTPC16result6ResultGlRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGlRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPC28internal7strconv12EiselProduct(param0, param1) {
  this.lo = param0;
  this.hi = param1;
}
function _M0TPC28internal7strconv7Decimal(param0, param1, param2, param3, param4, param5) {
  this.digits = param0;
  this.digits_num = param1;
  this.decimal_point = param2;
  this.negative = param3;
  this.truncated = param4;
  this.overflowed = param5;
}
function _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok.prototype.$tag = 1;
function $f64_convert_i64_u(a) {
  return Number(a);
}
function _M0DTPC16option6OptionGdE4None() {}
_M0DTPC16option6OptionGdE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGdE4None__ = new _M0DTPC16option6OptionGdE4None();
function _M0DTPC16option6OptionGdE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGdE4Some.prototype.$tag = 1;
function _M0DTPC14json4Json4Null() {}
_M0DTPC14json4Json4Null.prototype.$tag = 0;
function _M0DTPC14json4Json4True() {}
_M0DTPC14json4Json4True.prototype.$tag = 1;
var _M0DTPC14json4Json4True__ = new _M0DTPC14json4Json4True();
function _M0DTPC14json4Json5False() {}
_M0DTPC14json4Json5False.prototype.$tag = 2;
var _M0DTPC14json4Json5False__ = new _M0DTPC14json4Json5False();
function _M0DTPC14json4Json6Number(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json4Json6Number.prototype.$tag = 3;
function _M0DTPC14json4Json6String(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6String.prototype.$tag = 4;
function _M0DTPC14json4Json5Array(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json5Array.prototype.$tag = 5;
function _M0DTPC14json4Json6Object(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6Object.prototype.$tag = 6;
function _M0TPB5ArrayGRPC14json10WriteFrameE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC14json10WriteFrame5Array(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame5Array.prototype.$tag = 0;
function _M0DTPC14json10WriteFrame6Object(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame6Object.prototype.$tag = 1;
function _M0TPC13ref3RefGsE(param0) {
  this.val = param0;
}
function _M0TPC13ref3RefGuE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGRPC15bench7SummaryE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPC15bench5Bench(param0, param1, param2) {
  this.buffer = param0;
  this.summaries = param1;
  this._storage = param2;
}
var _M0FPC15bench23monotonic__clock__start = () => performance.now();
var _M0FPC15bench21monotonic__clock__end = (ts) => (performance.now() - ts) * 1000.0;
function _M0TPB8MutLocalGbE(param0) {
  this.val = param0;
}
function _M0TPB9ArrayViewGcE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP212yuxuan_2dfan8moonmark10TomlParser(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9) {
  this.chars = param0;
  this.pos = param1;
  this.version = param2;
  this.root = param3;
  this.current = param4;
  this.current_path = param5;
  this.defined = param6;
  this.dotted = param7;
  this.inline = param8;
  this.arrays = param9;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsbEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC16result6ResultGcRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGcRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGsRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGsRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGuRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPB8MutLocalGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEE(param0) {
  this.val = param0;
}
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue6String(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue6String.prototype.$tag = 0;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Integer(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue7Integer.prototype.$tag = 1;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float.prototype.$tag = 2;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Boolean(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue7Boolean.prototype.$tag = 3;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue8Datetime(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue8Datetime.prototype.$tag = 4;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array.prototype.$tag = 5;
function _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table.prototype.$tag = 6;
function _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(param0, param1) {
  this.name = param0;
  this.index = param1;
}
function _M0DTPC16result6ResultGURPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueERPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegEERPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueERPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegEERPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGURPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueERPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegEERPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueERPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegEERPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9TomlValueE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC16result6ResultGcRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGsRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRPB5ArrayGsERPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGsERPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPB5ArrayGsERPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGsERPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGiRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPB8MutLocalGsE(param0) {
  this.val = param0;
}
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGdsE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGdsE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGdsE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGdsE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGlsE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGlsE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGlsE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGlsE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE2Ok.prototype.$tag = 1;
function _M0TP212yuxuan_2dfan8moonmark7Options(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11) {
  this.gfm = param0;
  this.tables = param1;
  this.strikethrough = param2;
  this.task_lists = param3;
  this.autolinks = param4;
  this.footnotes = param5;
  this.tagfilter = param6;
  this.highlight = param7;
  this.definition_lists = param8;
  this.subscript = param9;
  this.superscript = param10;
  this.math = param11;
}
function _M0TP212yuxuan_2dfan8moonmark10ListMarker(param0, param1, param2, param3, param4, param5, param6) {
  this.is_ordered = param0;
  this.bullet = param1;
  this.number = param2;
  this.delimiter = param3;
  this.content_offset = param4;
  this.content_off = param5;
  this.content_col = param6;
}
function _M0TPB8MutLocalGRPB5ArrayGcEE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGUssEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPB5ArrayGcEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGbE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTP212yuxuan_2dfan8moonmark5Block7Heading(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP212yuxuan_2dfan8moonmark5Block7Heading.prototype.$tag = 0;
function _M0DTP212yuxuan_2dfan8moonmark5Block9Paragraph(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark5Block9Paragraph.prototype.$tag = 1;
function _M0DTP212yuxuan_2dfan8moonmark5Block9CodeBlock(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP212yuxuan_2dfan8moonmark5Block9CodeBlock.prototype.$tag = 2;
function _M0DTP212yuxuan_2dfan8moonmark5Block9HtmlBlock(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark5Block9HtmlBlock.prototype.$tag = 3;
function _M0DTP212yuxuan_2dfan8moonmark5Block13ThematicBreak() {}
_M0DTP212yuxuan_2dfan8moonmark5Block13ThematicBreak.prototype.$tag = 4;
var _M0DTP212yuxuan_2dfan8moonmark5Block13ThematicBreak__ = new _M0DTP212yuxuan_2dfan8moonmark5Block13ThematicBreak();
function _M0DTP212yuxuan_2dfan8moonmark5Block10BlockQuote(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark5Block10BlockQuote.prototype.$tag = 5;
function _M0DTP212yuxuan_2dfan8moonmark5Block4List(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
_M0DTP212yuxuan_2dfan8moonmark5Block4List.prototype.$tag = 6;
function _M0DTP212yuxuan_2dfan8moonmark5Block5Table(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP212yuxuan_2dfan8moonmark5Block5Table.prototype.$tag = 7;
function _M0DTP212yuxuan_2dfan8moonmark5Block14DefinitionList(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP212yuxuan_2dfan8moonmark5Block14DefinitionList.prototype.$tag = 8;
function _M0DTP212yuxuan_2dfan8moonmark5Block9MathBlock(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark5Block9MathBlock.prototype.$tag = 9;
function _M0TPB5ArrayGiE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPB5ArrayGRPB5ArrayGcEEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP212yuxuan_2dfan8moonmark7LinkRef(param0, param1) {
  this.dest = param0;
  this.title = param1;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark7LinkRefEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline4Text.prototype.$tag = 0;
function _M0DTP212yuxuan_2dfan8moonmark6Inline4Code(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline4Code.prototype.$tag = 1;
function _M0DTP212yuxuan_2dfan8moonmark6Inline4Emph(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline4Emph.prototype.$tag = 2;
function _M0DTP212yuxuan_2dfan8moonmark6Inline6Strong(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline6Strong.prototype.$tag = 3;
function _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline4Link.prototype.$tag = 4;
function _M0DTP212yuxuan_2dfan8moonmark6Inline5Image(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline5Image.prototype.$tag = 5;
function _M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak() {}
_M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak.prototype.$tag = 6;
var _M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak__ = new _M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak();
function _M0DTP212yuxuan_2dfan8moonmark6Inline9SoftBreak() {}
_M0DTP212yuxuan_2dfan8moonmark6Inline9SoftBreak.prototype.$tag = 7;
var _M0DTP212yuxuan_2dfan8moonmark6Inline9SoftBreak__ = new _M0DTP212yuxuan_2dfan8moonmark6Inline9SoftBreak();
function _M0DTP212yuxuan_2dfan8moonmark6Inline4Html(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline4Html.prototype.$tag = 8;
function _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed() {}
_M0DTP212yuxuan_2dfan8moonmark6Inline7Removed.prototype.$tag = 9;
var _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__ = new _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed();
function _M0DTP212yuxuan_2dfan8moonmark6Inline13Strikethrough(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline13Strikethrough.prototype.$tag = 10;
function _M0DTP212yuxuan_2dfan8moonmark6Inline11FootnoteRef(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline11FootnoteRef.prototype.$tag = 11;
function _M0DTP212yuxuan_2dfan8moonmark6Inline9Subscript(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline9Subscript.prototype.$tag = 12;
function _M0DTP212yuxuan_2dfan8moonmark6Inline11Superscript(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline11Superscript.prototype.$tag = 13;
function _M0DTP212yuxuan_2dfan8moonmark6Inline10MathInline(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline10MathInline.prototype.$tag = 14;
function _M0DTP212yuxuan_2dfan8moonmark6Inline11MathDisplay(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark6Inline11MathDisplay.prototype.$tag = 15;
function _M0TP212yuxuan_2dfan8moonmark5Delim(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
  this.kind = param0;
  this.node_idx = param1;
  this.char_pos = param2;
  this.length = param3;
  this.orig_length = param4;
  this.can_open = param5;
  this.can_close = param6;
  this.active = param7;
  this.is_image = param8;
  this.bang_idx = param9;
  this.bracket_after = param10;
}
function _M0TPB8MutLocalGRPB3MapGUcibEiEE(param0) {
  this.val = param0;
}
function _M0TPB9ArrayViewGUUcibEiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP212yuxuan_2dfan8moonmark12InlineParser(param0, param1, param2, param3, param4, param5) {
  this.text = param0;
  this.refs = param1;
  this.nodes = param2;
  this.delims = param3;
  this.buf = param4;
  this.opts = param5;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5DelimE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark8TocEntryE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP212yuxuan_2dfan8moonmark8TocEntry(param0, param1, param2) {
  this.level = param0;
  this.text = param1;
  this.anchor = param2;
}
function _M0TP212yuxuan_2dfan8moonmark6Stream(param0, param1) {
  this.pending = param0;
  this.opts = param1;
}
function _M0TPB9ArrayViewGUssEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB8MutLocalGcE(param0) {
  this.val = param0;
}
function _M0TP212yuxuan_2dfan8moonmark5Stats(param0, param1, param2, param3, param4, param5, param6) {
  this.blocks = param0;
  this.headings = param1;
  this.links = param2;
  this.images = param3;
  this.code_blocks = param4;
  this.list_items = param5;
  this.tables = param6;
}
function _M0TP212yuxuan_2dfan8moonmark8Renderer(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11) {
  this.refs = param0;
  this.sb = param1;
  this.stats = param2;
  this.tight = param3;
  this.opts = param4;
  this.footnote_defs = param5;
  this.footnote_labels = param6;
  this.footnote_order = param7;
  this.footnote_counts = param8;
  this.footnote_ref_labels = param9;
  this.footnote_ref_occs = param10;
  this.strip_html = param11;
}
function _M0TPB8MutLocalGRP212yuxuan_2dfan8moonmark7OptionsE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7DocPageE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP212yuxuan_2dfan8moonmark11DocAnalysis(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11, param12, param13, param14, param15, param16, param17) {
  this.words = param0;
  this.chars = param1;
  this.reading_minutes = param2;
  this.headings = param3;
  this.h1 = param4;
  this.h2 = param5;
  this.h3 = param6;
  this.h4 = param7;
  this.h5 = param8;
  this.h6 = param9;
  this.paragraphs = param10;
  this.links = param11;
  this.images = param12;
  this.code_blocks = param13;
  this.tables = param14;
  this.list_items = param15;
  this.blocks = param16;
  this.issues = param17;
}
function _M0TP212yuxuan_2dfan8moonmark9LintIssue(param0, param1, param2) {
  this.line = param0;
  this.rule = param1;
  this.message = param2;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9LintIssueE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPB7FailureE2Ok.prototype.$tag = 1;
function _M0TP212yuxuan_2dfan8moonmark10JsonParser(param0, param1, param2) {
  this.chars = param0;
  this.pos = param1;
  this.depth = param2;
}
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Null() {}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue4Null.prototype.$tag = 0;
var _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Null__ = new _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Null();
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Bool(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue4Bool.prototype.$tag = 1;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue3Int(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue3Int.prototype.$tag = 2;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float.prototype.$tag = 3;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue6String(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue6String.prototype.$tag = 4;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Array(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue5Array.prototype.$tag = 5;
function _M0DTP212yuxuan_2dfan8moonmark9JsonValue6Object(param0) {
  this._0 = param0;
}
_M0DTP212yuxuan_2dfan8moonmark9JsonValue6Object.prototype.$tag = 6;
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9JsonValueE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9JsonValueEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE2Ok.prototype.$tag = 1;
function $f64_convert_i64(a) {
  return Number(BigInt.asIntN(64, a));
}
function _M0TPB5ArrayGRPB5ArrayGiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7AlignedE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP212yuxuan_2dfan8moonmark7Aligned(param0, param1, param2) {
  this.kind = param0;
  this.a = param1;
  this.b = param2;
}
function _M0TPB5ArrayGURP212yuxuan_2dfan8moonmark8DiffKindssEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUisEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9DiffEntryE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP212yuxuan_2dfan8moonmark9DiffEntry(param0, param1, param2) {
  this.kind = param0;
  this.text = param1;
  this.tag = param2;
}
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGssE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGssE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUsRPC14json4JsonEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP212yuxuan_2dfan8moonmark13DocSiteConfig(param0, param1, param2, param3, param4, param5, param6) {
  this.title = param0;
  this.base_url = param1;
  this.gfm = param2;
  this.highlight = param3;
  this.definition_lists = param4;
  this.subscript = param5;
  this.superscript = param6;
}
function _M0TP212yuxuan_2dfan8moonmark7DocPage(param0, param1, param2, param3) {
  this.slug = param0;
  this.section = param1;
  this.order = param2;
  this.markdown = param3;
}
function _M0TPB8MutLocalGRPB13StringBuilderE(param0) {
  this.val = param0;
}
var _M0FP093moonbitlang_2fcore_2fref_2fRef_5bString_5d_24as_24_40moonbitlang_2fcore_2fbench_2eOpaqueValue = {};
var _M0FP091moonbitlang_2fcore_2fref_2fRef_5bUnit_5d_24as_24_40moonbitlang_2fcore_2fbench_2eOpaqueValue = {};
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
function _M0FP15Error10to__string(_e) {
  const _f = _M0FP15Error10_2amethods[_e.$tag]._1;
  return _f(_e);
}
var _M0FP15Error13_2amethods__0 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPB7FailureE };
var _M0FP15Error10_2amethods = [_M0FP15Error13_2amethods__0];
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
var _M0MPB4Iter4nextN6constrS784GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS785GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS800GcE = 0;
var _M0MPB4Iter4nextN6constrS801GcE = 0;
var _M0MPB4Iter4IterN6constrS820GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4IterN6constrS832GcE = 0;
var _M0FPC16double14not__a__number = $i64_reinterpret_f64(9221120237041090561n);
var _M0FPC16double8infinity = $i64_reinterpret_f64(9218868437227405312n);
var _M0FPC16double13neg__infinity = $i64_reinterpret_f64(18442240474082181120n);
var _M0FPC28internal7strconv14base__err__str = "invalid base";
var _M0FPC28internal7strconv15range__err__str = "value out of range";
var _M0FPC28internal7strconv16syntax__err__str = "invalid syntax";
var _M0FPC28internal7strconv17min__19digit__int = 1000000000000000000n;
var _M0FPC28internal7strconv27eisel__lemire__pow10__table = [18054884314459144840n, 1671618768450675795n, 11284302696536965525n, 1044761730281672372n, 14105378370671206906n, 5917638181279478369n, 17631722963339008632n, 16620419763454123769n, 11019826852086880395n, 10387762352158827356n, 13774783565108600494n, 8373016921771146291n, 17218479456385750618n, 1242899115359157055n, 10761549660241094136n, 5388497965526861063n, 13451937075301367670n, 6735622456908576329n, 16814921344126709587n, 17642900107990496220n, 10509325840079193492n, 8720969558280366185n, 13136657300098991865n, 10901211947850457732n, 16420821625123739831n, 18238200953240460069n, 10263013515702337394n, 18316404623416369399n, 12828766894627921743n, 13672133742415685941n, 16035958618284902179n, 12478481159592219522n, 10022474136428063862n, 5493207715531443249n, 12528092670535079827n, 16089881681269079869n, 15660115838168849784n, 15500666083158961933n, 9787572398855531115n, 9687916301974351208n, 12234465498569413894n, 7498209359040551106n, 15293081873211767368n, 149389661945913074n, 9558176170757354605n, 93368538716195671n, 11947720213446693256n, 4728396691822632493n, 14934650266808366570n, 5910495864778290617n, 9334156416755229106n, 8305745933913819539n, 11667695520944036383n, 1158810380537498616n, 14584619401180045478n, 15283571030954036982n, 18230774251475056848n, 9881091751837770420n, 11394233907171910530n, 6175682344898606512n, 14242792383964888162n, 16942974967978033949n, 17803490479956110203n, 11955346673117766628n, 11127181549972568877n, 5166248661484910190n, 13908976937465711096n, 11069496845283525642n, 17386221171832138870n, 13836871056604407053n, 10866388232395086794n, 4036358391950366504n, 13582985290493858492n, 14268820026792733938n, 16978731613117323115n, 17836025033490917422n, 10611707258198326947n, 8841672636718129437n, 13264634072747908684n, 6440404777470273892n, 16580792590934885855n, 8050505971837842365n, 10362995369334303659n, 11949095260039733334n, 12953744211667879574n, 10324683056622278764n, 16192180264584849468n, 3682481783923072647n, 10120112665365530917n, 11524923151806696212n, 12650140831706913647n, 571095884476206553n, 15812676039633642058n, 14548927910877421904n, 9882922524771026286n, 13704765962725776594n, 12353653155963782858n, 7907585416552444934n, 15442066444954728573n, 661109733835780360n, 9651291528096705358n, 2719036592861056677n, 12064114410120881697n, 12622167777931096654n, 15080143012651102122n, 1942651667131707105n, 9425089382906938826n, 5825843310384704845n, 11781361728633673532n, 16505676174835656864n, 14726702160792091916n, 2185351144835019464n, 18408377700990114895n, 2731688931043774330n, 11505236063118821809n, 8624834609543440812n, 14381545078898527261n, 15392729280356688919n, 17976931348623159077n, 5405853545163697437n, 11235582092889474423n, 5684501474941004850n, 14044477616111843029n, 2493940825248868159n, 17555597020139803786n, 7729112049988473103n, 10972248137587377366n, 9442381049670183593n, 13715310171984221708n, 2579604275232953683n, 17144137714980277135n, 3224505344041192104n, 10715086071862673209n, 8932844867666826921n, 13393857589828341511n, 15777742103010921555n, 16742321987285426889n, 15110491610336264040n, 10463951242053391806n, 2526528228819083169n, 13079939052566739757n, 12381532322878629770n, 16349923815708424697n, 1641857348316123500n, 10218702384817765435n, 12555375888766046947n, 12773377981022206794n, 11082533842530170780n, 15966722476277758493n, 4629795266307937667n, 9979201547673599058n, 5199465050656154994n, 12474001934591998822n, 15722703350174969551n, 15592502418239998528n, 10430007150863936130n, 9745314011399999080n, 6518754469289960081n, 12181642514249998850n, 8148443086612450102n, 15227053142812498563n, 962181821410786819n, 9516908214257811601n, 16742264702877599426n, 11896135267822264502n, 7092772823314835570n, 14870169084777830627n, 18089338065998320271n, 9293855677986144142n, 8999993282035256217n, 11617319597482680178n, 2026619565689294464n, 14521649496853350222n, 11756646493966393888n, 18152061871066687778n, 5472436080603216552n, 11345038669416679861n, 8031958568804398249n, 14181298336770849826n, 14651634229432885715n, 17726622920963562283n, 9091170749936331336n, 11079139325602226427n, 3376138709496513133n, 13848924157002783033n, 18055231442152805128n, 17311155196253478792n, 8733981247408842698n, 10819471997658424245n, 5458738279630526686n, 13524339997073030306n, 11435108867965546262n, 16905424996341287883n, 5070514048102157020n, 10565890622713304927n, 863228270850154185n, 13207363278391631158n, 14914093393844856443n, 16509204097989538948n, 9419244705451294746n, 10318252561243461842n, 15110399977761835024n, 12897815701554327303n, 9664627935347517973n, 16122269626942909129n, 7469098900757009562n, 10076418516839318205n, 16197401859041600736n, 12595523146049147757n, 6411694268519837208n, 15744403932561434696n, 12626303854077184414n, 9840252457850896685n, 7891439908798240259n, 12300315572313620856n, 14475985904425188227n, 15375394465392026070n, 18094982380531485284n, 9609621540870016294n, 6697677969404790399n, 12012026926087520367n, 17595469498610763806n, 15015033657609400459n, 17382650854836066854n, 9384396036005875287n, 8558313775058847832n, 11730495045007344109n, 6086206200396171886n, 14663118806259180136n, 12219443768922602761n, 18328898507823975170n, 15274304711153253452n, 11455561567389984481n, 14158126462898171311n, 14319451959237480602n, 3862600023340550427n, 17899314949046850752n, 14051622066030463842n, 11187071843154281720n, 8782263791269039901n, 13983839803942852150n, 10977829739086299876n, 17479799754928565188n, 4498915137003099037n, 10924874846830353242n, 12035193997481712706n, 13656093558537941553n, 5820620459997365075n, 17070116948172426941n, 11887461593424094248n, 10668823092607766838n, 9735506505103752857n, 13336028865759708548n, 2946011094524915263n, 16670036082199635685n, 3682513868156144079n, 10418772551374772303n, 4607414176811284001n, 13023465689218465379n, 1147581702586717097n, 16279332111523081723n, 15269535183515560084n, 10174582569701926077n, 7237616480483531100n, 12718228212127407596n, 13658706619031801779n, 15897785265159259495n, 17073383273789752224n, 9936115790724537184n, 17588393573759676996n, 12420144738405671481n, 3538747893490044629n, 15525180923007089351n, 9035120885289943691n, 9703238076879430844n, 12564479580947296663n, 12129047596099288555n, 15705599476184120828n, 15161309495124110694n, 15020313326802763131n, 9475818434452569184n, 4776009810824339053n, 11844773043065711480n, 5970012263530423816n, 14805966303832139350n, 7462515329413029771n, 9253728939895087094n, 52386062455755702n, 11567161174868858867n, 9288854614924470436n, 14458951468586073584n, 6999382250228200141n, 18073689335732591980n, 8749227812785250177n, 11296055834832869987n, 14691639419845557168n, 14120069793541087484n, 13752863256379558556n, 17650087241926359355n, 17191079070474448196n, 11031304526203974597n, 8438581409832836170n, 13789130657754968246n, 15159912780718433117n, 17236413322193710308n, 9726518939043265588n, 10772758326371068942n, 15302446373756816800n, 13465947907963836178n, 9904685930341245193n, 16832434884954795223n, 3157485376071780683n, 10520271803096747014n, 8890957387685944783n, 13150339753870933768n, 1890324697752655170n, 16437924692338667210n, 2362905872190818963n, 10273702932711667006n, 6088502188546649756n, 12842128665889583757n, 16833999772538088003n, 16052660832361979697n, 7207441660390446292n, 10032913020226237310n, 16033866083812498692n, 12541141275282796638n, 10818960567910847557n, 15676426594103495798n, 4300328673033783639n, 9797766621314684873n, 16522763475928278486n, 12247208276643356092n, 6818396289628184396n, 15309010345804195115n, 8522995362035230495n, 9568131466127621947n, 3021029092058325107n, 11960164332659527433n, 17611344420355070096n, 14950205415824409292n, 8179122470161673908n, 9343878384890255807n, 14335323580705822000n, 11679847981112819759n, 13307468457454889596n, 14599809976391024699n, 12022649553391224092n, 18249762470488780874n, 10416625923311642211n, 11406101544055488046n, 11122077220497164286n, 14257626930069360058n, 4679224488766679549n, 17822033662586700072n, 15072402647813125244n, 11138771039116687545n, 9420251654883203278n, 13923463798895859431n, 16387000587031392001n, 17404329748619824289n, 15872064715361852097n, 10877706092887390181n, 3002511419460075705n, 13597132616109237726n, 8364825292752482535n, 16996415770136547158n, 1232659579085827361n, 10622759856335341973n, 14605470292210805812n, 13278449820419177467n, 4421779809981343554n, 16598062275523971834n, 915538744049291538n, 10373788922202482396n, 5183897733458195115n, 12967236152753102995n, 6479872166822743894n, 16209045190941378744n, 3488154190101041964n, 10130653244338361715n, 2180096368813151227n, 12663316555422952143n, 16560178516298602746n, 15829145694278690179n, 16088537126945865529n, 9893216058924181362n, 7749492695127472003n, 12366520073655226703n, 463493832054564196n, 15458150092069033378n, 14414425345350368957n, 9661343807543145861n, 13620701859271368502n, 12076679759428932327n, 3190819268807046916n, 15095849699286165408n, 17823582141290972357n, 9434906062053853380n, 11139738838306857723n, 11793632577567316725n, 13924673547883572154n, 14742040721959145907n, 3570783879572301480n, 18427550902448932383n, 18298537904747540562n, 11517219314030582739n, 18354115218108294707n, 14396524142538228424n, 18330958004207980480n, 17995655178172785531n, 4466953431550423984n, 11247284486357990957n, 486002885505321038n, 14059105607947488696n, 5219189625309039202n, 17573882009934360870n, 6523987031636299002n, 10983676256208975543n, 17912549950054850588n, 13729595320261219429n, 17779001419141175331n, 17161994150326524287n, 8388693718644305452n, 10726246343954077679n, 12160462601793772764n, 13407807929942597099n, 10588892233814828051n, 16759759912428246374n, 8624429273841147159n, 10474849945267653984n, 778582277723329070n, 13093562431584567480n, 973227847154161338n, 16366953039480709350n, 1216534808942701673n, 10229345649675443343n, 14595392310871352257n, 12786682062094304179n, 13632554370161802418n, 15983352577617880224n, 12429006944274865118n, 9989595361011175140n, 7768129340171790699n, 12486994201263968925n, 9710161675214738374n, 15608742751579961156n, 16749388112445810871n, 9755464219737475723n, 1244995533423855986n, 12194330274671844653n, 15391302472061983695n, 15242912843339805817n, 5404070034795315907n, 9526820527087378635n, 14906758817815542202n, 11908525658859223294n, 14021762503842039848n, 14885657073574029118n, 8303831092947774002n, 9303535670983768199n, 578208414664970847n, 11629419588729710248n, 14557818573613377271n, 14536774485912137810n, 18197273217016721589n, 18170968107390172263n, 13523219484416126178n, 11356855067118857664n, 15369541205401160717n, 14196068833898572081n, 765182433041899281n, 17745086042373215101n, 5568164059729762005n, 11090678776483259438n, 5785945546544795205n, 13863348470604074297n, 16455803970035769814n, 17329185588255092872n, 6734696907262548556n, 10830740992659433045n, 4209185567039092847n, 13538426240824291306n, 9873167977226253963n, 16923032801030364133n, 3118087934678041646n, 10576895500643977583n, 4254647968387469981n, 13221119375804971979n, 706623942056949572n, 16526399219756214973n, 14718337982853350677n, 10328999512347634358n, 11504804248497038125n, 12911249390434542948n, 5157633273766521849n, 16139061738043178685n, 6447041592208152311n, 10086913586276986678n, 6335244004343789146n, 12608641982846233347n, 17142427042284512241n, 15760802478557791684n, 16816347784428252397n, 9850501549098619803n, 1286845328412881940n, 12313126936373274753n, 15443614715798266137n, 15391408670466593442n, 5469460339465668959n, 9619630419041620901n, 8030098730593431003n, 12024538023802026126n, 14649309431669176658n, 15030672529752532658n, 9088264752731695015n, 9394170331095332911n, 10291851488884697288n, 11742712913869166139n, 8253128342678483706n, 14678391142336457674n, 5704724409920716729n, 18347988927920572092n, 16354277549255671720n, 11467493079950357558n, 998051431430019017n, 14334366349937946947n, 10470936326142299579n, 17917957937422433684n, 8476984389250486570n, 11198723710889021052n, 14521487280136329914n, 13998404638611276315n, 18151859100170412392n, 17498005798264095394n, 18078137856785627587n, 10936253623915059621n, 15910522178918405146n, 13670317029893824527n, 6053094668365842720n, 17087896287367280659n, 2954682317029915496n, 10679935179604550411n, 17987577512639554849n, 13349918974505688014n, 17872785872372055657n, 16687398718132110018n, 13117610303610293764n, 10429624198832568761n, 12810192458183821506n, 13037030248540710952n, 2177682517447613171n, 16296287810675888690n, 2722103146809516464n, 10185179881672430431n, 6313000485183335694n, 12731474852090538039n, 3279564588051781713n, 15914343565113172548n, 17934513790346890853n, 9946464728195732843n, 1985699082112030975n, 12433080910244666053n, 16317181907922202431n, 15541351137805832567n, 6561419329620589327n, 9713344461128645354n, 11018416108653950185n, 12141680576410806693n, 4549648098962661924n, 15177100720513508366n, 10298746142130715309n, 9485687950320942729n, 1825030320404309164n, 11857109937901178411n, 6892973918932774359n, 14821387422376473014n, 4004531380238580045n, 9263367138985295633n, 16337890167931276240n, 11579208923731619542n, 6587304654631931588n, 14474011154664524427n, 17457502855144690293n, 18092513943330655534n, 17210192550503474962n, 11307821214581659709n, 6144684325637283947n, 14134776518227074636n, 12292541425473992838n, 17668470647783843295n, 15365676781842491048n, 11042794154864902059n, 16521077016292638761n, 13803492693581127574n, 16039660251938410547n, 17254365866976409468n, 10826203278068237376n, 10783978666860255917n, 15989749085647424168n, 13479973333575319897n, 6152128301777116498n, 16849966666969149871n, 12301846395648783526n, 10531229166855718669n, 14606183024921571560n, 13164036458569648337n, 4422670725869800738n, 16455045573212060421n, 10140024425764638826n, 10284403483257537763n, 8643358275316593218n, 12855504354071922204n, 6192511825718353619n, 16069380442589902755n, 7740639782147942024n, 10043362776618689222n, 2532056854628769813n, 12554203470773361527n, 12388443105140738074n, 15692754338466701909n, 10873867862998534689n, 9807971461541688693n, 9102010423587778132n, 12259964326927110866n, 15989199047912110569n, 15324955408658888583n, 10763126773035362404n, 9578097130411805364n, 13644483260788183358n, 11972621413014756705n, 17055604075985229198n, 14965776766268445882n, 7484447039699372786n, 9353610478917778676n, 9289465418239495895n, 11692013098647223345n, 11611831772799369869n, 14615016373309029182n, 679731660717048624n, 18268770466636286477n, 10073036612751086588n, 11417981541647679048n, 8601490892183123069n, 14272476927059598810n, 10751863615228903837n, 17840596158824498513n, 4216457482181353988n, 11150372599265311570n, 14164500972431816002n, 13937965749081639463n, 8482254178684994195n, 17422457186352049329n, 5991131704928854840n, 10889035741470030830n, 15273672361649004035n, 13611294676837538538n, 9868718415206479236n, 17014118346046923173n, 3112525982153323237n, 10633823966279326983n, 4251171748059520975n, 13292279957849158729n, 702278666647013314n, 16615349947311448411n, 5489534351736154547n, 10384593717069655257n, 1125115960621402640n, 12980742146337069071n, 6018080969204141204n, 16225927682921336339n, 2910915193077788601n, 10141204801825835211n, 17960223060169475539n, 12676506002282294014n, 17838592806784456520n, 15845632502852867518n, 13074868971625794843n, 9903520314283042199n, 3560107088838733872n, 12379400392853802748n, 18285191916330581053n, 15474250491067253436n, 4409745821703674700n, 9671406556917033397n, 11979463175419572495n, 12089258196146291747n, 1139270913992301907n, 15111572745182864683n, 15259146697772541096n, 9444732965739290427n, 7231123676894144233n, 11805916207174113034n, 4427218577690292387n, 14757395258967641292n, 14757395258967641292n, 9223372036854775808n, 0n, 11529215046068469760n, 0n, 14411518807585587200n, 0n, 18014398509481984000n, 0n, 11258999068426240000n, 0n, 14073748835532800000n, 0n, 17592186044416000000n, 0n, 10995116277760000000n, 0n, 13743895347200000000n, 0n, 17179869184000000000n, 0n, 10737418240000000000n, 0n, 13421772800000000000n, 0n, 16777216000000000000n, 0n, 10485760000000000000n, 0n, 13107200000000000000n, 0n, 16384000000000000000n, 0n, 10240000000000000000n, 0n, 12800000000000000000n, 0n, 16000000000000000000n, 0n, 10000000000000000000n, 0n, 12500000000000000000n, 0n, 15625000000000000000n, 0n, 9765625000000000000n, 0n, 12207031250000000000n, 0n, 15258789062500000000n, 0n, 9536743164062500000n, 0n, 11920928955078125000n, 0n, 14901161193847656250n, 0n, 9313225746154785156n, 4611686018427387904n, 11641532182693481445n, 5764607523034234880n, 14551915228366851806n, 11817445422220181504n, 18189894035458564758n, 5548434740920451072n, 11368683772161602973n, 17302829768357445632n, 14210854715202003717n, 7793479155164643328n, 17763568394002504646n, 14353534962383192064n, 11102230246251565404n, 4359273333062107136n, 13877787807814456755n, 5449091666327633920n, 17347234759768070944n, 2199678564482154496n, 10842021724855044340n, 1374799102801346560n, 13552527156068805425n, 1718498878501683200n, 16940658945086006781n, 6759809616554491904n, 10587911840678754238n, 6530724019560251392n, 13234889800848442797n, 17386777061305090048n, 16543612251060553497n, 7898413271349198848n, 10339757656912845935n, 16465723340661719040n, 12924697071141057419n, 15970468157399760896n, 16155871338926321774n, 15351399178322313216n, 10097419586828951109n, 4982938468024057856n, 12621774483536188886n, 10840359103457460224n, 15777218104420236108n, 4327076842467049472n, 9860761315262647567n, 11927795063396681728n, 12325951644078309459n, 10298057810818464256n, 15407439555097886824n, 8260886245095692416n, 9629649721936179265n, 5163053903184807760n, 12037062152420224081n, 11065503397408397604n, 15046327690525280101n, 18443565265187884909n, 9403954806578300063n, 13833071299956122020n, 11754943508222875079n, 12679653106517764621n, 14693679385278593849n, 11237880364719817872n, 18367099231598242312n, 212292400617608628n, 11479437019748901445n, 132682750386005392n, 14349296274686126806n, 4777539456409894645n, 17936620343357658507n, 15195296357367144114n, 11210387714598536567n, 7191217214140771119n, 14012984643248170709n, 4377335499248575995n, 17516230804060213386n, 10083355392488107898n, 10947644252537633366n, 10913783138732455340n, 13684555315672041708n, 4418856886560793367n, 17105694144590052135n, 5523571108200991709n, 10691058840368782584n, 10369760970266701674n, 13363823550460978230n, 12962201212833377092n, 16704779438076222788n, 6979379479186945558n, 10440487148797639242n, 13585484211346616781n, 13050608935997049053n, 7758483227328495169n, 16313261169996311316n, 14309790052588006865n, 10195788231247694572n, 18166990819722280098n, 12744735289059618216n, 4261994450943298507n, 15930919111324522770n, 5327493063679123134n, 9956824444577826731n, 7941369183226839863n, 12446030555722283414n, 5315025460606161924n, 15557538194652854267n, 15867153862612478214n, 9723461371658033917n, 7611128154919104931n, 12154326714572542396n, 14125596212076269068n, 15192908393215677995n, 17656995265095336336n, 9495567745759798747n, 8729779031470891258n, 11869459682199748434n, 6300537770911226168n, 14836824602749685542n, 17099044250493808518n, 9273015376718553464n, 6075216638131242420n, 11591269220898191830n, 7594020797664053025n, 14489086526122739788n, 269153960225290473n, 18111358157653424735n, 336442450281613091n, 11319598848533390459n, 7127805559067090038n, 14149498560666738074n, 4298070930406474644n, 17686873200833422592n, 14595960699862869113n, 11054295750520889120n, 9122475437414293195n, 13817869688151111400n, 11403094296767866494n, 17272337110188889250n, 14253867870959833118n, 10795210693868055781n, 13520353437777283602n, 13494013367335069727n, 3065383741939440791n, 16867516709168837158n, 17666787732706464701n, 10542197943230523224n, 6430056314514152534n, 13177747429038154030n, 8037570393142690668n, 16472184286297692538n, 823590954573587527n, 10295115178936057836n, 5126430365035880108n, 12868893973670072295n, 6408037956294850135n, 16086117467087590369n, 3398361426941174765n, 10053823416929743980n, 13653190937906703988n, 12567279271162179975n, 17066488672383379985n, 15709099088952724969n, 16721424822051837077n, 9818186930595453106n, 3533361486141316317n, 12272733663244316382n, 13640073894531421205n, 15340917079055395478n, 7826720331309500698n, 9588073174409622174n, 280014188641050032n, 11985091468012027717n, 9573389772656088348n, 14981364335015034646n, 16578423234247498339n, 9363352709384396654n, 5749828502977298558n, 11704190886730495817n, 16410657665576399005n, 14630238608413119772n, 6678264026688335045n, 18287798260516399715n, 8347830033360418806n, 11429873912822749822n, 2911550761636567802n, 14287342391028437277n, 12862810488900485560n, 17859177988785546597n, 2243455055843443238n, 11161986242990966623n, 3708002419115845976n, 13952482803738708279n, 23317005467419566n, 17440603504673385348n, 13864204312116438170n, 10900377190420865842n, 17888499731927549664n, 13625471488026082303n, 13137252628054661272n, 17031839360032602879n, 11809879766640938686n, 10644899600020376799n, 14298703881791668535n, 13306124500025470999n, 13261693833812197764n, 16632655625031838749n, 11965431273837859301n, 10395409765644899218n, 9784237555362356015n, 12994262207056124023n, 3006924907348169211n, 16242827758820155028n, 17593714189467375226n, 10151767349262596893n, 1772699331562333708n, 12689709186578246116n, 6827560182880305039n, 15862136483222807645n, 8534450228600381299n, 9913835302014254778n, 7639874402088932264n, 12392294127517818473n, 326470965756389522n, 15490367659397273091n, 5019774725622874806n, 9681479787123295682n, 831516194300602802n, 12101849733904119602n, 10262767279730529310n, 15127312167380149503n, 3605087062808385830n, 9454570104612593439n, 9170708441896323000n, 11818212630765741799n, 6851699533943015846n, 14772765788457177249n, 3952938399001381903n, 9232978617785735780n, 13999801545444333449n, 11541223272232169725n, 17499751931805416812n, 14426529090290212157n, 8039631859474607303n, 18033161362862765196n, 14661225842770647033n, 11270725851789228247n, 18386638188586430203n, 14088407314736535309n, 18371611717305649850n, 17610509143420669137n, 9129456591349898601n, 11006568214637918210n, 17235125415662156385n, 13758210268297397763n, 12320534732722919674n, 17197762835371747204n, 10788982397476261688n, 10748601772107342002n, 15966486035277439363n, 13435752215134177503n, 10734735507242023396n, 16794690268917721879n, 8806733365625141341n, 10496681418073576174n, 12421737381156795194n, 13120851772591970218n, 6303799689591218185n, 16401064715739962772n, 17103121648843798539n, 10250665447337476733n, 1466078993672598279n, 12813331809171845916n, 6444284760518135752n, 16016664761464807395n, 8055355950647669691n, 10010415475915504622n, 2728754459941099604n, 12513019344894380777n, 12634315111781150314n, 15641274181117975972n, 1957835834444274180n, 9775796363198734982n, 10447019433382447170n, 12219745453998418728n, 3835402254873283155n, 15274681817498023410n, 4794252818591603944n, 9546676135936264631n, 7608094030047140369n, 11933345169920330789n, 4898431519131537557n, 14916681462400413486n, 10734725417341809851n, 9322925914000258429n, 2097517367411243253n, 11653657392500323036n, 7233582727691441970n, 14567071740625403795n, 9041978409614302462n, 18208839675781754744n, 6690786993590490174n, 11380524797363596715n, 4181741870994056359n, 14225655996704495894n, 615491320315182544n, 17782069995880619867n, 9992736187248753989n, 11113793747425387417n, 3939617107816777291n, 13892242184281734271n, 9536207403198359517n, 17365302730352167839n, 7308573235570561493n, 10853314206470104899n, 11485387299872682789n, 13566642758087631124n, 9745048106413465582n, 16958303447609538905n, 12181310133016831978n, 10598939654755961816n, 695789805494438130n, 13248674568444952270n, 869737256868047663n, 16560843210556190337n, 10310543607939835386n, 10350527006597618960n, 17973304801030866876n, 12938158758247023701n, 4019886927579031980n, 16172698447808779626n, 9636544677901177879n, 10107936529880487266n, 10634526442115624078n, 12634920662350609083n, 4069786015789754290n, 15793650827938261354n, 475546501309804958n, 9871031767461413346n, 4908902581746016003n, 12338789709326766682n, 15359500264037295811n, 15423487136658458353n, 9976003293191843956n, 9639679460411536470n, 17764217104313372233n, 12049599325514420588n, 12981899343536939483n, 15061999156893025735n, 16227374179421174354n, 9413749473058141084n, 17059637889779315827n, 11767186841322676356n, 2877803288514593168n, 14708983551653345445n, 3597254110643241460n, 18386229439566681806n, 9108253656731439729n, 11491393399729176129n, 1080972517029761926n, 14364241749661470161n, 5962901664714590312n, 17955302187076837701n, 12065313099320625794n, 11222063866923023563n, 9846663696289085073n, 14027579833653779454n, 7696643601933968437n, 17534474792067224318n, 397432465562684739n, 10959046745042015198n, 14083453346258841674n, 13698808431302518998n, 8380944645968776284n, 17123510539128148748n, 1252808770606194547n, 10702194086955092967n, 10006377518483647400n, 13377742608693866209n, 7896285879677171346n, 16722178260867332761n, 14482043368023852087n, 10451361413042082976n, 2133748077373825698n, 13064201766302603720n, 2667185096717282123n, 16330252207878254650n, 3333981370896602653n, 10206407629923909156n, 6695424375237764562n, 12758009537404886445n, 8369280469047205703n, 15947511921756108056n, 15073286604736395033n, 9967194951097567535n, 9420804127960246895n, 12458993688871959419n, 7164319141522920715n, 15573742111089949274n, 4343712908476262990n, 9733588819431218296n, 7326506586225052273n, 12166986024289022870n, 9158133232781315341n, 15208732530361278588n, 2224294504121868368n, 9505457831475799117n, 10613556101930943538n, 11881822289344748896n, 17878631145841067327n, 14852277861680936121n, 3901544858591782542n, 9282673663550585075n, 13967680582688333849n, 11603342079438231344n, 12847914709933029407n, 14504177599297789180n, 16059893387416286759n, 18130221999122236476n, 1628122660560806833n, 11331388749451397797n, 10240948699705280078n, 14164235936814247246n, 17412871893058988002n, 17705294921017809058n, 12542717829468959195n, 11065809325636130661n, 12450884661845487401n, 13832261657045163327n, 1728547772024695539n, 17290327071306454158n, 15995742770313033136n, 10806454419566533849n, 5385653213018257806n, 13508068024458167311n, 11343752534700210161n, 16885085030572709139n, 9568004649947874797n, 10553178144107943212n, 3674159897003727796n, 13191472680134929015n, 4592699871254659745n, 16489340850168661269n, 1129188820640936778n, 10305838031355413293n, 3011586022114279438n, 12882297539194266616n, 8376168546070237202n, 16102871923992833270n, 10470210682587796502n, 10064294952495520794n, 1932195658189984910n, 12580368690619400992n, 11638616609592256945n, 15725460863274251240n, 14548270761990321182n, 9828413039546407025n, 9092669226243950738n, 12285516299433008781n, 15977522551232326327n, 15356895374291260977n, 6136845133758244197n, 9598059608932038110n, 15364743254667372383n, 11997574511165047638n, 9982557031479439671n, 14996968138956309548n, 3254824252494523781n, 9373105086847693467n, 11257637194663853171n, 11716381358559616834n, 9460360474902428559n, 14645476698199521043n, 2602078556773259891n, 18306845872749401303n, 17087656251248738576n, 11441778670468375814n, 17597314184671543466n, 14302223338085469768n, 12773270693984653525n, 17877779172606837210n, 15966588367480816906n, 11173611982879273256n, 14590803748102898470n, 13967014978599091570n, 18238504685128623088n, 17458768723248864463n, 13574758819556003052n, 10911730452030540289n, 15401753289863583763n, 13639663065038175362n, 5417133557047315992n, 17049578831297719202n, 15994788983163920798n, 10655986769561074501n, 14608429132904838403n, 13319983461951343127n, 4425478360848884291n, 16649979327439178909n, 920161932633717460n, 10406237079649486818n, 2880944217109767365n, 13007796349561858522n, 12824552308241985014n, 16259745436952323153n, 6807318348447705459n, 10162340898095201970n, 15783789013848285672n, 12702926122619002463n, 10506364230455581282n, 15878657653273753079n, 8521269269642088699n, 9924161033296095674n, 12243322321167387293n, 12405201291620119593n, 6080780864604458308n, 15506501614525149491n, 12212662099182960789n, 9691563509078218432n, 5327070802775656541n, 12114454386347773040n, 6658838503469570676n, 15143067982934716300n, 8323548129336963345n, 9464417489334197687n, 14425589617690377899n, 11830521861667747109n, 13420301003685584469n, 14788152327084683887n, 2940318199324816875n, 9242595204427927429n, 8755227902219092403n, 11553244005534909286n, 15555720896201253407n, 14441555006918636608n, 10221279083396790951n, 18051943758648295760n, 12776598854245988689n, 11282464849155184850n, 7985374283903742931n, 14103081061443981063n, 758345818024902856n, 17628851326804976328n, 14782990327813292282n, 11018032079253110205n, 9239368954883307676n, 13772540099066387756n, 16160897212031522499n, 17215675123832984696n, 1754377441329851508n, 10759796952395615435n, 1096485900831157192n, 13449746190494519293n, 15205665431321110202n, 16812182738118149117n, 5172023733869224041n, 10507614211323843198n, 5538357842881958977n, 13134517764154803997n, 16146319340457224530n, 16418147205193504997n, 6347841120289366950n, 10261342003245940623n, 6273243709394548296n, 12826677504057425779n, 3229868618315797466n, 16033346880071782223n, 17872393828176910545n, 10020841800044863889n, 18087775170251650946n, 12526052250056079862n, 8774660907532399971n, 15657565312570099828n, 1744954097560724156n, 9785978320356312392n, 10313968347830228405n, 12232472900445390490n, 12892460434787785506n, 15290591125556738113n, 6892203506629956075n, 9556619453472961320n, 15836842237712192307n, 11945774316841201651n, 1349308723430688768n, 14932217896051502063n, 15521693959570524672n, 9332636185032188789n, 16618587752372659776n, 11665795231290235987n, 6938176635183661008n, 14582244039112794984n, 4061034775552188356n, 18227805048890993730n, 5076293469440235445n, 11392378155556871081n, 7784369436827535057n, 14240472694446088851n, 14342147814461806725n, 17800590868057611064n, 13315998749649870503n, 11125369292536006915n, 8322499218531169064n, 13906711615670008644n, 5791438004736573426n, 17383389519587510805n, 7239297505920716783n, 10864618449742194253n, 6830403950414141941n, 13580773062177742816n, 13149690956445065330n, 16975966327722178520n, 16437113695556331663n, 10609978954826361575n, 10273196059722707289n, 13262473693532951969n, 8229809056225996208n, 16578092116916189961n, 14898947338709883164n, 10361307573072618726n, 2394313059052595121n, 12951634466340773407n, 12216263360670519709n, 16189543082925966759n, 10658643182410761733n, 10118464426828729224n, 13579181016647807939n, 12648080533535911530n, 16973976270809759924n, 15810100666919889413n, 11994098301657424097n, 9881312916824930883n, 9802154447749584012n, 12351641146031163604n, 7641007041259592112n, 15439551432538954505n, 9551258801574490140n, 9649719645336846565n, 17498751797052526097n, 12062149556671058207n, 8038381691033493909n, 15077686945838822759n, 5436291095364479483n];
var _M0FPC28internal7strconv12double__info = new _M0TPC28internal7strconv9FloatInfo(52, 11, -1023);
var _M0FPC28internal7strconv25min__exponent__fast__path = 18446744073709551594n;
var _M0FPC28internal7strconv25max__exponent__fast__path = 22n;
var _M0FPC28internal7strconv36max__exponent__disguised__fast__path = 37n;
var _M0FPC28internal7strconv25max__mantissa__fast__path = 9007199254740992n;
var _M0FPC28internal7strconv6powtab = [1, 3, 6, 9, 13, 16, 19, 23, 26, 29, 33, 36, 39, 43, 46, 49, 53, 56, 59];
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2648 = { _0: 0, _1: "" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2649 = { _0: 1, _1: "5" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2650 = { _0: 1, _1: "25" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2651 = { _0: 1, _1: "125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2652 = { _0: 2, _1: "625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2653 = { _0: 2, _1: "3125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2654 = { _0: 2, _1: "15625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2655 = { _0: 3, _1: "78125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2656 = { _0: 3, _1: "390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2657 = { _0: 3, _1: "1953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2658 = { _0: 4, _1: "9765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2659 = { _0: 4, _1: "48828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2660 = { _0: 4, _1: "244140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2661 = { _0: 4, _1: "1220703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2662 = { _0: 5, _1: "6103515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2663 = { _0: 5, _1: "30517578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2664 = { _0: 5, _1: "152587890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2665 = { _0: 6, _1: "762939453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2666 = { _0: 6, _1: "3814697265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2667 = { _0: 6, _1: "19073486328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2668 = { _0: 7, _1: "95367431640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2669 = { _0: 7, _1: "476837158203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2670 = { _0: 7, _1: "2384185791015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2671 = { _0: 7, _1: "11920928955078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2672 = { _0: 8, _1: "59604644775390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2673 = { _0: 8, _1: "298023223876953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2674 = { _0: 8, _1: "1490116119384765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2675 = { _0: 9, _1: "7450580596923828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2676 = { _0: 9, _1: "37252902984619140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2677 = { _0: 9, _1: "186264514923095703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2678 = { _0: 10, _1: "931322574615478515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2679 = { _0: 10, _1: "4656612873077392578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2680 = { _0: 10, _1: "23283064365386962890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2681 = { _0: 10, _1: "116415321826934814453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2682 = { _0: 11, _1: "582076609134674072265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2683 = { _0: 11, _1: "2910383045673370361328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2684 = { _0: 11, _1: "14551915228366851806640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2685 = { _0: 12, _1: "72759576141834259033203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2686 = { _0: 12, _1: "363797880709171295166015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2687 = { _0: 12, _1: "1818989403545856475830078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2688 = { _0: 13, _1: "9094947017729282379150390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2689 = { _0: 13, _1: "45474735088646411895751953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2690 = { _0: 13, _1: "227373675443232059478759765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2691 = { _0: 13, _1: "1136868377216160297393798828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2692 = { _0: 14, _1: "5684341886080801486968994140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2693 = { _0: 14, _1: "28421709430404007434844970703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2694 = { _0: 14, _1: "142108547152020037174224853515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2695 = { _0: 15, _1: "710542735760100185871124267578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2696 = { _0: 15, _1: "3552713678800500929355621337890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2697 = { _0: 15, _1: "17763568394002504646778106689453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2698 = { _0: 16, _1: "88817841970012523233890533447265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2699 = { _0: 16, _1: "444089209850062616169452667236328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2700 = { _0: 16, _1: "2220446049250313080847263336181640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2701 = { _0: 16, _1: "11102230246251565404236316680908203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2702 = { _0: 17, _1: "55511151231257827021181583404541015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2703 = { _0: 17, _1: "277555756156289135105907917022705078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2704 = { _0: 17, _1: "1387778780781445675529539585113525390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2705 = { _0: 18, _1: "6938893903907228377647697925567626953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2706 = { _0: 18, _1: "34694469519536141888238489627838134765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2707 = { _0: 18, _1: "173472347597680709441192448139190673828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2708 = { _0: 19, _1: "867361737988403547205962240695953369140625" };
var _M0FPC28internal7strconv19left__shift__cheats = [_M0FPC28internal7strconv19left__shift__cheatsN5tupleS2648, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2649, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2650, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2651, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2652, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2653, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2654, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2655, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2656, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2657, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2658, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2659, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2660, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2661, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2662, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2663, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2664, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2665, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2666, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2667, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2668, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2669, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2670, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2671, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2672, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2673, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2674, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2675, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2676, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2677, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2678, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2679, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2680, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2681, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2682, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2683, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2684, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2685, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2686, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2687, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2688, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2689, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2690, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2691, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2692, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2693, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2694, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2695, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2696, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2697, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2698, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2699, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2700, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2701, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2702, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2703, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2704, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2705, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2706, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2707, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS2708];
var _M0FPC28internal7strconv10int__pow10 = [1n, 10n, 100n, 1000n, 10000n, 100000n, 1000000n, 10000000n, 100000000n, 1000000000n, 10000000000n, 100000000000n, 1000000000000n, 10000000000000n, 100000000000000n, 1000000000000000n];
var _M0FPC28internal7strconv5table = [1, 10, 100, 1000, 10000, 100000, 1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000, 1e+12, 1e+13, 1e+14, 1e+15, 1e+16, 1e+17, 1e+18, 1e+19, 1e+20, 1e+21, 1e+22, 0, 0, 0, 0, 0, 0, 0, 0, 0];
var _M0FPC28internal7strconv12checked__mulN6constrS2906 = 0n;
var _M0FP212yuxuan_2dfan8moonmark13punct__ranges = new _M0TPB5ArrayGUiiEE([{ _0: 161, _1: 169 }, { _0: 171, _1: 172 }, { _0: 174, _1: 177 }, { _0: 180, _1: 180 }, { _0: 182, _1: 184 }, { _0: 187, _1: 187 }, { _0: 191, _1: 191 }, { _0: 215, _1: 215 }, { _0: 247, _1: 247 }, { _0: 706, _1: 709 }, { _0: 722, _1: 735 }, { _0: 741, _1: 747 }, { _0: 749, _1: 749 }, { _0: 751, _1: 767 }, { _0: 885, _1: 885 }, { _0: 894, _1: 894 }, { _0: 900, _1: 901 }, { _0: 903, _1: 903 }, { _0: 1014, _1: 1014 }, { _0: 1154, _1: 1154 }, { _0: 1370, _1: 1375 }, { _0: 1417, _1: 1418 }, { _0: 1421, _1: 1423 }, { _0: 1470, _1: 1470 }, { _0: 1472, _1: 1472 }, { _0: 1475, _1: 1475 }, { _0: 1478, _1: 1478 }, { _0: 1523, _1: 1524 }, { _0: 1542, _1: 1551 }, { _0: 1563, _1: 1563 }, { _0: 1565, _1: 1567 }, { _0: 1642, _1: 1645 }, { _0: 1748, _1: 1748 }, { _0: 1758, _1: 1758 }, { _0: 1769, _1: 1769 }, { _0: 1789, _1: 1790 }, { _0: 1792, _1: 1805 }, { _0: 2038, _1: 2041 }, { _0: 2046, _1: 2047 }, { _0: 2096, _1: 2110 }, { _0: 2142, _1: 2142 }, { _0: 2184, _1: 2184 }, { _0: 2404, _1: 2405 }, { _0: 2416, _1: 2416 }, { _0: 2546, _1: 2547 }, { _0: 2554, _1: 2555 }, { _0: 2557, _1: 2557 }, { _0: 2678, _1: 2678 }, { _0: 2800, _1: 2801 }, { _0: 2928, _1: 2928 }, { _0: 3059, _1: 3066 }, { _0: 3191, _1: 3191 }, { _0: 3199, _1: 3199 }, { _0: 3204, _1: 3204 }, { _0: 3407, _1: 3407 }, { _0: 3449, _1: 3449 }, { _0: 3572, _1: 3572 }, { _0: 3647, _1: 3647 }, { _0: 3663, _1: 3663 }, { _0: 3674, _1: 3675 }, { _0: 3841, _1: 3863 }, { _0: 3866, _1: 3871 }, { _0: 3892, _1: 3892 }, { _0: 3894, _1: 3894 }, { _0: 3896, _1: 3896 }, { _0: 3898, _1: 3901 }, { _0: 3973, _1: 3973 }, { _0: 4030, _1: 4037 }, { _0: 4039, _1: 4044 }, { _0: 4046, _1: 4058 }, { _0: 4170, _1: 4175 }, { _0: 4254, _1: 4255 }, { _0: 4347, _1: 4347 }, { _0: 4960, _1: 4968 }, { _0: 5008, _1: 5017 }, { _0: 5120, _1: 5120 }, { _0: 5741, _1: 5742 }, { _0: 5787, _1: 5788 }, { _0: 5867, _1: 5869 }, { _0: 5941, _1: 5942 }, { _0: 6100, _1: 6102 }, { _0: 6104, _1: 6107 }, { _0: 6144, _1: 6154 }, { _0: 6464, _1: 6464 }, { _0: 6468, _1: 6469 }, { _0: 6622, _1: 6655 }, { _0: 6686, _1: 6687 }, { _0: 6816, _1: 6822 }, { _0: 6824, _1: 6829 }, { _0: 7002, _1: 7018 }, { _0: 7028, _1: 7038 }, { _0: 7164, _1: 7167 }, { _0: 7227, _1: 7231 }, { _0: 7294, _1: 7295 }, { _0: 7360, _1: 7367 }, { _0: 7379, _1: 7379 }, { _0: 8125, _1: 8125 }, { _0: 8127, _1: 8129 }, { _0: 8141, _1: 8143 }, { _0: 8157, _1: 8159 }, { _0: 8173, _1: 8175 }, { _0: 8189, _1: 8190 }, { _0: 8208, _1: 8231 }, { _0: 8240, _1: 8286 }, { _0: 8314, _1: 8318 }, { _0: 8330, _1: 8334 }, { _0: 8352, _1: 8384 }, { _0: 8448, _1: 8449 }, { _0: 8451, _1: 8454 }, { _0: 8456, _1: 8457 }, { _0: 8468, _1: 8468 }, { _0: 8470, _1: 8472 }, { _0: 8478, _1: 8483 }, { _0: 8485, _1: 8485 }, { _0: 8487, _1: 8487 }, { _0: 8489, _1: 8489 }, { _0: 8494, _1: 8494 }, { _0: 8506, _1: 8507 }, { _0: 8512, _1: 8516 }, { _0: 8522, _1: 8525 }, { _0: 8527, _1: 8527 }, { _0: 8586, _1: 8587 }, { _0: 8592, _1: 9254 }, { _0: 9280, _1: 9290 }, { _0: 9372, _1: 9449 }, { _0: 9472, _1: 10101 }, { _0: 10132, _1: 11123 }, { _0: 11126, _1: 11157 }, { _0: 11159, _1: 11263 }, { _0: 11493, _1: 11498 }, { _0: 11513, _1: 11516 }, { _0: 11518, _1: 11519 }, { _0: 11632, _1: 11632 }, { _0: 11776, _1: 11822 }, { _0: 11824, _1: 11869 }, { _0: 11904, _1: 11929 }, { _0: 11931, _1: 12019 }, { _0: 12032, _1: 12245 }, { _0: 12272, _1: 12283 }, { _0: 12289, _1: 12292 }, { _0: 12296, _1: 12320 }, { _0: 12336, _1: 12336 }, { _0: 12342, _1: 12343 }, { _0: 12349, _1: 12351 }, { _0: 12443, _1: 12444 }, { _0: 12448, _1: 12448 }, { _0: 12539, _1: 12539 }, { _0: 12688, _1: 12689 }, { _0: 12694, _1: 12703 }, { _0: 12736, _1: 12771 }, { _0: 12800, _1: 12830 }, { _0: 12842, _1: 12871 }, { _0: 12880, _1: 12880 }, { _0: 12896, _1: 12927 }, { _0: 12938, _1: 12976 }, { _0: 12992, _1: 13311 }, { _0: 19904, _1: 19967 }, { _0: 42128, _1: 42182 }, { _0: 42238, _1: 42239 }, { _0: 42509, _1: 42511 }, { _0: 42611, _1: 42611 }, { _0: 42622, _1: 42622 }, { _0: 42738, _1: 42743 }, { _0: 42752, _1: 42774 }, { _0: 42784, _1: 42785 }, { _0: 42889, _1: 42890 }, { _0: 43048, _1: 43051 }, { _0: 43062, _1: 43065 }, { _0: 43124, _1: 43127 }, { _0: 43214, _1: 43215 }, { _0: 43256, _1: 43258 }, { _0: 43260, _1: 43260 }, { _0: 43310, _1: 43311 }, { _0: 43359, _1: 43359 }, { _0: 43457, _1: 43469 }, { _0: 43486, _1: 43487 }, { _0: 43612, _1: 43615 }, { _0: 43639, _1: 43641 }, { _0: 43742, _1: 43743 }, { _0: 43760, _1: 43761 }, { _0: 43867, _1: 43867 }, { _0: 43882, _1: 43883 }, { _0: 44011, _1: 44011 }, { _0: 64297, _1: 64297 }, { _0: 64434, _1: 64450 }, { _0: 64830, _1: 64847 }, { _0: 64975, _1: 64975 }, { _0: 65020, _1: 65023 }, { _0: 65040, _1: 65049 }, { _0: 65072, _1: 65106 }, { _0: 65108, _1: 65126 }, { _0: 65128, _1: 65131 }, { _0: 65281, _1: 65295 }, { _0: 65306, _1: 65312 }, { _0: 65339, _1: 65344 }, { _0: 65371, _1: 65381 }, { _0: 65504, _1: 65510 }, { _0: 65512, _1: 65518 }, { _0: 65532, _1: 65533 }, { _0: 65792, _1: 65794 }, { _0: 65847, _1: 65855 }, { _0: 65913, _1: 65929 }, { _0: 65932, _1: 65934 }, { _0: 65936, _1: 65948 }, { _0: 65952, _1: 65952 }, { _0: 66000, _1: 66044 }, { _0: 66463, _1: 66463 }, { _0: 66512, _1: 66512 }, { _0: 66927, _1: 66927 }, { _0: 67671, _1: 67671 }, { _0: 67703, _1: 67704 }, { _0: 67871, _1: 67871 }, { _0: 67903, _1: 67903 }, { _0: 68176, _1: 68184 }, { _0: 68223, _1: 68223 }, { _0: 68296, _1: 68296 }, { _0: 68336, _1: 68342 }, { _0: 68409, _1: 68415 }, { _0: 68505, _1: 68508 }, { _0: 69293, _1: 69293 }, { _0: 69461, _1: 69465 }, { _0: 69510, _1: 69513 }, { _0: 69703, _1: 69709 }, { _0: 69819, _1: 69820 }, { _0: 69822, _1: 69825 }, { _0: 69952, _1: 69955 }, { _0: 70004, _1: 70005 }, { _0: 70085, _1: 70088 }, { _0: 70093, _1: 70093 }, { _0: 70107, _1: 70107 }, { _0: 70109, _1: 70111 }, { _0: 70200, _1: 70205 }, { _0: 70313, _1: 70313 }, { _0: 70731, _1: 70735 }, { _0: 70746, _1: 70747 }, { _0: 70749, _1: 70749 }, { _0: 70854, _1: 70854 }, { _0: 71105, _1: 71127 }, { _0: 71233, _1: 71235 }, { _0: 71264, _1: 71276 }, { _0: 71353, _1: 71353 }, { _0: 71484, _1: 71487 }, { _0: 71739, _1: 71739 }, { _0: 72004, _1: 72006 }, { _0: 72162, _1: 72162 }, { _0: 72255, _1: 72262 }, { _0: 72346, _1: 72348 }, { _0: 72350, _1: 72354 }, { _0: 72448, _1: 72457 }, { _0: 72769, _1: 72773 }, { _0: 72816, _1: 72817 }, { _0: 73463, _1: 73464 }, { _0: 73539, _1: 73551 }, { _0: 73685, _1: 73713 }, { _0: 73727, _1: 73727 }, { _0: 74864, _1: 74868 }, { _0: 77809, _1: 77810 }, { _0: 92782, _1: 92783 }, { _0: 92917, _1: 92917 }, { _0: 92983, _1: 92991 }, { _0: 92996, _1: 92997 }, { _0: 93847, _1: 93850 }, { _0: 94178, _1: 94178 }, { _0: 113820, _1: 113820 }, { _0: 113823, _1: 113823 }, { _0: 118608, _1: 118723 }, { _0: 118784, _1: 119029 }, { _0: 119040, _1: 119078 }, { _0: 119081, _1: 119140 }, { _0: 119146, _1: 119148 }, { _0: 119171, _1: 119172 }, { _0: 119180, _1: 119209 }, { _0: 119214, _1: 119274 }, { _0: 119296, _1: 119361 }, { _0: 119365, _1: 119365 }, { _0: 119552, _1: 119638 }, { _0: 120513, _1: 120513 }, { _0: 120539, _1: 120539 }, { _0: 120571, _1: 120571 }, { _0: 120597, _1: 120597 }, { _0: 120629, _1: 120629 }, { _0: 120655, _1: 120655 }, { _0: 120687, _1: 120687 }, { _0: 120713, _1: 120713 }, { _0: 120745, _1: 120745 }, { _0: 120771, _1: 120771 }, { _0: 120832, _1: 121343 }, { _0: 121399, _1: 121402 }, { _0: 121453, _1: 121460 }, { _0: 121462, _1: 121475 }, { _0: 121477, _1: 121483 }, { _0: 123215, _1: 123215 }, { _0: 123647, _1: 123647 }, { _0: 125278, _1: 125279 }, { _0: 126124, _1: 126124 }, { _0: 126128, _1: 126128 }, { _0: 126254, _1: 126254 }, { _0: 126704, _1: 126705 }, { _0: 126976, _1: 127019 }, { _0: 127024, _1: 127123 }, { _0: 127136, _1: 127150 }, { _0: 127153, _1: 127167 }, { _0: 127169, _1: 127183 }, { _0: 127185, _1: 127221 }, { _0: 127245, _1: 127405 }, { _0: 127462, _1: 127490 }, { _0: 127504, _1: 127547 }, { _0: 127552, _1: 127560 }, { _0: 127568, _1: 127569 }, { _0: 127584, _1: 127589 }, { _0: 127744, _1: 128727 }, { _0: 128732, _1: 128748 }, { _0: 128752, _1: 128764 }, { _0: 128768, _1: 128886 }, { _0: 128891, _1: 128985 }, { _0: 128992, _1: 129003 }, { _0: 129008, _1: 129008 }, { _0: 129024, _1: 129035 }, { _0: 129040, _1: 129095 }, { _0: 129104, _1: 129113 }, { _0: 129120, _1: 129159 }, { _0: 129168, _1: 129197 }, { _0: 129200, _1: 129201 }, { _0: 129280, _1: 129619 }, { _0: 129632, _1: 129645 }, { _0: 129648, _1: 129660 }, { _0: 129664, _1: 129672 }, { _0: 129680, _1: 129725 }, { _0: 129727, _1: 129733 }, { _0: 129742, _1: 129755 }, { _0: 129760, _1: 129768 }, { _0: 129776, _1: 129784 }, { _0: 129792, _1: 129938 }, { _0: 129940, _1: 129994 }], 334);
var _M0FP212yuxuan_2dfan8moonmark16json__max__depth = 1000;
var _M0FPB4seed = _M0FPB12random__seed();
var _M0MPC16string10StringView4findN6constrS1018 = 0;
var _M0MPC16string6String4trimN6recordS1528 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FPC28internal7strconv17parse__scientificN8exp__numS2778 = 0n;
var _M0FPC28internal7strconv20parse__int64_2einnerN6recordS2912 = new _M0TPC16string10StringView("", 0, 0);
var _M0MPC16string10StringView4trimN6recordS1504 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0MPC16string6String9trim__endN6recordS1521 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
function _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGcE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGiE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGbE(self) {
  return self.buf;
}
function _M0MPC16string10StringView12unsafe__view(self, start, end) {
  return new _M0TPC16string10StringView(self.str, self.start + start | 0, self.start + end | 0);
}
function _M0FPB4rotl(x, r) {
  return x << r | (x >>> (32 - r | 0) | 0);
}
function _M0FPB13consume4__acc(acc, input) {
  return Math.imul(_M0FPB4rotl((acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0, 17), 668265263) | 0;
}
function _M0MPB6Hasher8consume4(self, input) {
  self.acc = _M0FPB13consume4__acc(self.acc, input);
}
function _M0MPB6Hasher13combine__uint(self, value) {
  self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
  _M0MPB6Hasher8consume4(self, value);
}
function _M0MPB18UninitializedArray6lengthGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGcE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGiE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGbE(self) {
  return self.length;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGURP212yuxuan_2dfan8moonmark8DiffKindssEEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGURP212yuxuan_2dfan8moonmark8DiffKindssEEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0FPB11range__fits(offset, len, length) {
  return offset >= 0 && offset <= (length - len | 0);
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGdE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGdE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGcE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGcE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGiE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGiE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGbE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGbE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPC13int3Int16unsafe__to__char(self) {
  return self;
}
function _M0MPC14byte4Byte8to__char(self) {
  return self;
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0MPB13StringBuilder10to__string(self) {
  return self.val;
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0MPC16uint166UInt1622is__leading__surrogate(self) {
  return self >= 55296 && self <= 56319;
}
function _M0MPC16uint166UInt1623is__trailing__surrogate(self) {
  return self >= 56320 && self <= 57343;
}
function _M0FPB32code__point__of__surrogate__pair(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function _M0MPC16uint166UInt1616unsafe__to__char(self) {
  return self;
}
function _M0MPC16string6String16unsafe__char__at(self, index) {
  const c1 = self.charCodeAt(index);
  if (_M0MPC16uint166UInt1622is__leading__surrogate(c1)) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return _M0FPB32code__point__of__surrogate__pair(c1, c2);
  } else {
    return _M0MPC16uint166UInt1616unsafe__to__char(c1);
  }
}
function _M0IPC14byte4BytePB3Add3add(self, that) {
  return (self + that | 0) & 255;
}
function _M0IPC14byte4BytePB3Div3div(self, that) {
  if (that === 0) {
    $panic();
  }
  return (self / that | 0) & 255;
}
function _M0IPC14byte4BytePB3Mod3mod(self, that) {
  if (that === 0) {
    $panic();
  }
  return (self % that | 0) & 255;
}
function _M0IPC14byte4BytePB3Sub3sub(self, that) {
  return (self - that | 0) & 255;
}
function _M0MPC14byte4Byte7to__hexN14to__hex__digitS716(i) {
  return i < 10 ? _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Add3add(i, 48)) : _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Sub3sub(_M0IPC14byte4BytePB3Add3add(i, 97), 10));
}
function _M0MPC14byte4Byte7to__hex(b) {
  const _self = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS716(_M0IPC14byte4BytePB3Div3div(b, 16)));
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS716(_M0IPC14byte4BytePB3Mod3mod(b, 16)));
  return _M0MPB13StringBuilder10to__string(_self);
}
function _M0MPC16uint646UInt648to__byte(self) {
  return (Number(BigInt.asIntN(32, self)) | 0) & 255;
}
function _M0MPC16uint166UInt166UInt16(self) {
  return self;
}
function _M0MPB6Hasher12combine__int(self, value) {
  _M0MPB6Hasher13combine__uint(self, value);
}
function _M0MPC16uint166UInt168to__uint(self) {
  return self;
}
function _M0MPB6Hasher7combineGcE(self, value) {
  _M0IPC14char4CharPB4Hash13hash__combine(value, self);
}
function _M0MPB6Hasher7combineGUcibEE(self, value) {
  _M0IPC15tuple6Tuple3PB4Hash13hash__combineGcibE(value, self);
}
function _M0MPB6Hasher7combineGiE(self, value) {
  _M0IPC13int3IntPB4Hash13hash__combine(value, self);
}
function _M0MPB6Hasher7combineGbE(self, value) {
  _M0IPC14bool4BoolPB4Hash13hash__combine(value, self);
}
function _M0IPC15tuple6Tuple3PB4Hash13hash__combineGcibE(self, hasher) {
  const _a = self._0;
  const _b = self._1;
  const _c = self._2;
  _M0MPB6Hasher7combineGcE(hasher, _a);
  _M0MPB6Hasher7combineGiE(hasher, _b);
  _M0MPB6Hasher7combineGbE(hasher, _c);
}
function _M0IPC15tuple6Tuple3PB2Eq5equalGcibE(self, other) {
  return self._0 === other._0 && (self._1 === other._1 && self._2 === other._2);
}
function _M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(x, y) {
  return !_M0IPC16string10StringViewPB2Eq5equal(x, y);
}
function _M0IP016_24default__implPB2Eq10not__equalGsE(x, y) {
  return !(x === y);
}
function _M0IP016_24default__implPB2Eq10not__equalGbE(x, y) {
  return !(x === y);
}
function _M0IP016_24default__implPB7Compare2gtGsE(x, y) {
  return _M0IPC16string6StringPB7Compare7compare(x, y) > 0;
}
function _M0MPB6Hasher14Hasher_2einner(seed) {
  return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
}
function _M0MPB6Hasher6Hasher(seed$46$opt) {
  let seed;
  if (seed$46$opt === undefined) {
    seed = _M0FPB4seed;
  } else {
    const _Some = seed$46$opt;
    seed = _Some;
  }
  return _M0MPB6Hasher14Hasher_2einner(seed);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0MPB6Hasher8finalize(self) {
  return _M0FPB13finalize__acc(self.acc);
}
function _M0IP016_24default__implPB4Hash4hashGUcibEE(self) {
  const h = _M0MPB6Hasher6Hasher(undefined);
  _M0MPB6Hasher7combineGUcibEE(h, self);
  return _M0MPB6Hasher8finalize(h);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
  const len = self.length;
  const lo = start <= 0 ? 0 : start >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(start)) && _M0MPC16uint166UInt1622is__leading__surrogate(self.charCodeAt(start - 1 | 0)) ? start + 1 | 0 : start;
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    hi = _e <= 0 ? 0 : _e >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(_e)) && _M0MPC16uint166UInt1622is__leading__surrogate(self.charCodeAt(_e - 1 | 0)) ? _e - 1 | 0 : _e;
  }
  return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
}
function _M0MPC16string10StringView4data(self) {
  return self.str;
}
function _M0MPC16string10StringView13start__offset(self) {
  return self.start;
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16string6StringPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGdE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16double6DoublePB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show10to__stringGRPB7FailureE(self) {
  const logger = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB7FailurePB4Show6output(self, { self: logger, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  return _M0MPB13StringBuilder10to__string(logger);
}
function _M0MPB4Iter4nextGUsRPC14json4JsonEE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = _M0MPB4Iter4nextN6constrS785GUsRPC14json4JsonEE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS784GUsRPC14json4JsonEE;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === -1) {
    self.size_hint = _M0MPB4Iter4nextN6constrS801GcE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS800GcE;
    }
  }
  return result;
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0MPC15int645Int6418to__string_2einner(self, radix) {
  return _M0FPB21int64__to__string__js(self, radix);
}
function _M0MPB4Iter4IterGUsRPC14json4JsonEE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS820GUsRPC14json4JsonEE;
  }
  return new _M0TPB4IterGUsRPC14json4JsonEE(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS832GcE;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0MPC16string10StringView4iter(self) {
  const start = self.start;
  const end = self.end;
  const index = new _M0TPB8MutLocalGiE(start);
  return _M0MPB4Iter4IterGcE(() => {
    if (index.val < end) {
      const c1 = self.str.charCodeAt(index.val);
      if (_M0MPC16uint166UInt1622is__leading__surrogate(c1) && (index.val + 1 | 0) < self.end) {
        const c2 = self.str.charCodeAt(index.val + 1 | 0);
        if (_M0MPC16uint166UInt1623is__trailing__surrogate(c2)) {
          index.val = index.val + 2 | 0;
          return _M0FPB32code__point__of__surrogate__pair(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return _M0MPC16uint166UInt1616unsafe__to__char(c1);
    } else {
      return -1;
    }
  }, undefined);
}
function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
      } else {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0IPC16string10StringViewPB2Eq5equal(self, other) {
  const len = self.end - self.start | 0;
  if (len === (other.end - other.start | 0)) {
    if (self.str === other.str && self.start === other.start) {
      return true;
    }
    return _M0MPC16string6String20unsafe__range__equal(self.str, self.start, other.str, other.start, len);
  } else {
    return false;
  }
}
function _M0MPC16string6String11from__array(chars) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(Math.imul(chars.end - chars.start | 0, 4) | 0);
  const _bind = chars.end - chars.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = chars.buf[chars.start + _ | 0];
      _M0IPB13StringBuilderPB6Logger11write__char(buf, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0MPC16string6String19exact__view_2einner(self, start, end) {
  const len = self.length;
  let end$2;
  if (end === undefined) {
    end$2 = len;
  } else {
    const _Some = end;
    const _end = _Some;
    end$2 = _end;
  }
  if (start >= 0 && (start <= end$2 && end$2 <= len)) {
    if (start < len) {
      if (!_M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(start))) {
      } else {
        $panic();
      }
    }
    if (end$2 < len) {
      if (!_M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(end$2))) {
      } else {
        $panic();
      }
    }
    return new _M0TPC16string10StringView(self, start, end$2);
  } else {
    return $panic();
  }
}
function _M0MPC16string6String24char__length__ge_2einner(self, len, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  let _tmp = start;
  let _tmp$2 = 0;
  while (true) {
    const index = _tmp;
    const count = _tmp$2;
    if (index < end$2 && count < len) {
      const c1 = self.charCodeAt(index);
      if (_M0MPC16uint166UInt1622is__leading__surrogate(c1) && (index + 1 | 0) < end$2) {
        const c2 = self.charCodeAt(index + 1 | 0);
        if (_M0MPC16uint166UInt1623is__trailing__surrogate(c2)) {
          _tmp = index + 2 | 0;
          _tmp$2 = count + 1 | 0;
          continue;
        } else {
          $panic("invalid surrogate pair");
        }
      }
      _tmp = index + 1 | 0;
      _tmp$2 = count + 1 | 0;
      continue;
    } else {
      return count >= len;
    }
  }
}
function _M0MPC16string6String31offset__of__nth__char__backward(self, n, start_offset, end_offset) {
  let _tmp = end_offset;
  let _tmp$2 = 0;
  while (true) {
    const utf16_offset = _tmp;
    const char_count = _tmp$2;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (_M0MPC16uint166UInt1623is__trailing__surrogate(c)) {
        _tmp = utf16_offset - 2 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        _tmp = utf16_offset - 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp = start_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset = _tmp;
      const char_count = _tmp$2;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (_M0MPC16uint166UInt1622is__leading__surrogate(c)) {
          _tmp = utf16_offset + 2 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset + 1 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function _M0MPC16string6String29offset__of__nth__char_2einner(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? _M0MPC16string6String30offset__of__nth__char__forward(self, i, start, end$2) : _M0MPC16string6String31offset__of__nth__char__backward(self, -i | 0, start, end$2);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0FPB19kmp__failure__table(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k;
      } else {
        $oob();
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function _M0FPB24find__pattern__kmp__from(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = _M0FPB19kmp__failure__table(pattern);
  let k = 0;
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (k === m) {
        return (i - m | 0) + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB42find__two__anchor__candidate__from__string(data, start, candidate_end, first, last_offset, last) {
  return _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last);
}
function _M0FPB21string__ranges__equal(left, left_start, right, right_start, length) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FPB29two__anchor__should__fallback(failures, scanned) {
  if (failures > 64) {
    return true;
  } else {
    if (8 === 0) {
      $panic();
    }
    return failures > (4 + (scanned / 8 | 0) | 0);
  }
}
function _M0FPB22find__by__two__anchors(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = _M0MPC16string10StringView13start__offset(target);
  const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp = target_start;
  let _tmp$2 = 0;
  while (true) {
    const pos = _tmp;
    const failures = _tmp$2;
    if (pos < candidate_end) {
      const found = _M0FPB42find__two__anchor__candidate__from__string(_M0MPC16string10StringView4data(target), pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if (_M0FPB21string__ranges__equal(_M0MPC16string10StringView4data(target), found + 1 | 0, _M0MPC16string10StringView4data(pattern), pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (_M0FPB29two__anchor__should__fallback(failures$2, scanned)) {
        return _M0FPB24find__pattern__kmp__from(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0FPB13find__pattern(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = _M0MPC16string10StringView13start__offset(target);
    const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
    const found = _M0FPB13js__index__of(_M0MPC16string10StringView4data(target), target_start, target_start + (target.end - target.start | 0) | 0, _M0FPB13js__substring(_M0MPC16string10StringView4data(pattern), pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return _M0FPB22find__by__two__anchors(target, pattern);
  }
}
function _M0FPB24find__code__unit__scalar(data, start, end, code) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB30find__code__unit__from__string(data, start, end, code) {
  return (end - start | 0) <= 8 ? _M0FPB24find__code__unit__scalar(data, start, end, code) : _M0FPB13js__index__of(data, start, end, _M0FPB22js__code__unit__string(code));
}
function _M0FPB28find__code__unit__from__view(target, start, end, code) {
  const target_start = _M0MPC16string10StringView13start__offset(target);
  const found = _M0FPB30find__code__unit__from__string(_M0MPC16string10StringView4data(target), target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function _M0MPC16string10StringView16find__code__unit(self, code) {
  const found = _M0FPB28find__code__unit__from__view(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function _M0MPC16string10StringView4find(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return _M0MPC16string10StringView4findN6constrS1018;
    }
    case 1: {
      return _M0MPC16string10StringView16find__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : _M0FPB13find__pattern(self, str);
    }
  }
}
function _M0IPC16string6StringPB4Show10to__string(self) {
  return self;
}
function _M0MPC16string6String6repeat(self, n) {
  if (n < 0) {
    return $panic("negative repeat count");
  } else {
    if (n === 0) {
      return "";
    } else {
      if (n === 1) {
        return self;
      } else {
        const len = self.length;
        const total = Math.imul(len, n) | 0;
        let _tmp;
        if (len === 0) {
          _tmp = true;
        } else {
          if (n === 0) {
            $panic();
          }
          _tmp = (total / n | 0) === len;
        }
        if (_tmp) {
          const buf = _M0MPB13StringBuilder21StringBuilder_2einner(total);
          const str = _M0IPC16string6StringPB4Show10to__string(self);
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < n) {
              _M0IPB13StringBuilderPB6Logger13write__string(buf, str);
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          return _M0MPB13StringBuilder10to__string(buf);
        } else {
          return $panic("repeat result too large");
        }
      }
    }
  }
}
function _M0MPC16string10StringView11has__suffix(self, str) {
  const self_len = self.end - self.start | 0;
  const str_len = str.end - str.start | 0;
  if (str_len <= self_len) {
    const start = self_len - str_len | 0;
    return str_len === 0 || self.str.charCodeAt(self.start + start | 0) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start + start | 0, str.str, str.start, str_len) : false;
  } else {
    return false;
  }
}
function _M0MPC16string6String11has__suffix(self, str) {
  return _M0MPC16string10StringView11has__suffix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = str.end - str.start | 0;
  return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0MPC16string6String11has__prefix(self, str) {
  return _M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC15array5Array13Array_2einnerGcE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGcE([], 0) : new _M0TPB5ArrayGcE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0MPC15array5Array13Array_2einnerGsE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGsE([], 0) : new _M0TPB5ArrayGsE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0MPC15array5Array6lengthGUiiEE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGcE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGiE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGbE(self) {
  return self.len;
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self) {
  return _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self).length;
}
function _M0MPC15array5Array8capacityGcE(self) {
  return _M0MPC15array5Array6bufferGcE(self).length;
}
function _M0MPC15array5Array8capacityGiE(self) {
  return _M0MPC15array5Array6bufferGiE(self).length;
}
function _M0MPC15array5Array8capacityGbE(self) {
  return _M0MPC15array5Array6bufferGbE(self).length;
}
function _M0MPC15array5Array14resize__bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGcE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGiE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGbE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, new_cap);
}
function _M0MPC15array5Array7reallocGcE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGcE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGcE(self, new_cap);
}
function _M0MPC15array5Array7reallocGiE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGiE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGiE(self, new_cap);
}
function _M0MPC15array5Array7reallocGbE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGbE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGbE(self, new_cap);
}
function _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self).length) {
    _M0MPC15array5Array7reallocGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGcE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGcE(self).length) {
    _M0MPC15array5Array7reallocGcE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGiE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGiE(self).length) {
    _M0MPC15array5Array7reallocGiE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGbE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGbE(self).length) {
    _M0MPC15array5Array7reallocGbE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0MPC16string10StringView8contains(self, str) {
  const _bind = str.end - str.start | 0;
  switch (_bind) {
    case 0: {
      return true;
    }
    case 1: {
      return _M0MPC16string10StringView20contains__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      const _bind$2 = _M0MPC16string10StringView4find(self, str);
      return !(_bind$2 === undefined);
    }
  }
}
function _M0MPC16string6String8contains(self, str) {
  return _M0MPC16string10StringView8contains(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC14char4Char8to__uint(self) {
  return self;
}
function _M0FPB23build__ascii__char__set(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind = chars.str;
  const _bind$2 = chars.start;
  const _bind$3 = chars.end;
  let _tmp = _bind$2;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
          break _L;
        }
      }
      const code = _M0MPC14char4Char8to__uint(_decoded_char);
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind = code >>> 5 | 0;
    switch (_bind) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end && _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _M0MPC16uint166UInt168to__uint(str.charCodeAt(pos)))) {
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = end;
  while (true) {
    const pos = _tmp;
    if (pos > start && _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _M0MPC16uint166UInt168to__uint(str.charCodeAt(pos - 1 | 0)))) {
      _tmp = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB26string__trim__start__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0FPB24string__trim__end__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0MPC16string10StringView14contains__char(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return _M0MPC16string10StringView20contains__code__unit(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp = 0;
            while (true) {
              const i = _tmp;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp = i + 2 | 0;
                  continue;
                }
                _tmp = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView24trim__start__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 0, x.start, x.end));
      const _tmp$2 = x.str;
      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 1, x.start, x.end);
      let _tmp$3;
      if (_bind === undefined) {
        _tmp$3 = x.end;
      } else {
        const _Some = _bind;
        _tmp$3 = _Some;
      }
      const _x = new _M0TPC16string10StringView(_tmp$2, _tmp$3, x.end);
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(_M0MPC16string10StringView24trim__start__with__chars(self, chars), chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, end);
  }
}
function _M0MPC16string10StringView4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string10StringView4trimN6recordS1504;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView12trim_2einner(self, chars);
}
function _M0MPC16string10StringView17trim__end_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(self, chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const end = _M0FPB24string__trim__end__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, self.start, end);
  }
}
function _M0MPC16string6String17trim__end_2einner(self, chars) {
  return _M0MPC16string10StringView17trim__end_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String9trim__end(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string6String9trim__endN6recordS1521;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String17trim__end_2einner(self, chars);
}
function _M0MPC16string6String12trim_2einner(self, chars) {
  return _M0MPC16string10StringView12trim_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string6String4trimN6recordS1528;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String12trim_2einner(self, chars);
}
function _M0MPC16string10StringView9is__empty(self) {
  return (self.end - self.start | 0) === 0;
}
function _M0MPB4Iter3mapGcRPC16string10StringViewE(self, f) {
  return new _M0TPB4IterGRPC16string10StringViewE(() => {
    const _bind = _M0MPB4Iter4nextGcE(self);
    if (_bind === -1) {
      return undefined;
    } else {
      const _Some = _bind;
      const _x = _Some;
      return f(_x);
    }
  }, self.size_hint);
}
function _M0IPC14char4CharPB4Show10to__string(self) {
  return String.fromCodePoint(self);
}
function _M0MPC16string10StringView5split(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return _M0MPB4Iter3mapGcRPC16string10StringViewE(_M0MPC16string10StringView4iter(self), (c) => {
      const _bind = _M0IPC14char4CharPB4Show10to__string(c);
      return new _M0TPC16string10StringView(_bind, 0, _bind.length);
    });
  }
  const remaining = new _M0TPB8MutLocalGORPC16string10StringViewE(self);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    const _bind = remaining.val;
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _view = _Some;
      const _bind$2 = _M0MPC16string10StringView4find(_view, sep);
      if (_bind$2 === undefined) {
        remaining.val = undefined;
        return _view;
      } else {
        const _Some$2 = _bind$2;
        const _end = _Some$2;
        remaining.val = _M0MPC16string10StringView12unsafe__view(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return _M0MPC16string10StringView12unsafe__view(_view, 0, _end);
      }
    }
  }, undefined);
}
function _M0MPC16string6String5split(self, sep) {
  return _M0MPC16string10StringView5split(new _M0TPC16string10StringView(self, 0, self.length), sep);
}
function _M0MPB4Iter9to__arrayGsE(self) {
  const _bind = self.size_hint;
  let result;
  if (_bind === undefined) {
    result = new _M0TPB5ArrayGsE([], 0);
  } else {
    const _Some = _bind;
    const _n = _Some;
    result = _M0MPC15array5Array13Array_2einnerGsE(_n);
  }
  while (true) {
    const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(self);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(result, _x);
      continue;
    }
  }
  return result;
}
function _M0MPC14char4Char20is__ascii__uppercase(self) {
  return self >= 65 && self <= 90;
}
function _M0IPC16string6StringPB7Compare7compare(self, other) {
  const len = self.length;
  const _bind = $compare_int(len, other.length);
  if (_bind === 0) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const x = self.charCodeAt(i);
        const y = other.charCodeAt(i);
        if (x !== y) {
          return x < y ? -1 : 1;
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return 0;
  } else {
    return _bind;
  }
}
function _M0MPC16string6String9to__array(self) {
  const chars = _M0MPC15array5Array13Array_2einnerGcE(self.length);
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = self.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
          break _L;
        }
      }
      _M0MPC15array5Array4pushGcE(chars, _decoded_char);
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return chars;
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0MPC15array13ReadOnlyArray2atGUisEE(self, index) {
  return index >>> 0 < self.length ? self[index] : $oob();
}
function _M0MPC15array13ReadOnlyArray2atGiE(self, index) {
  return index >>> 0 < self.length ? self[index] : $oob();
}
function _M0MPC15array13ReadOnlyArray2atGdE(self, index) {
  return index >>> 0 < self.length ? self[index] : $oob();
}
function _M0MPC15array13ReadOnlyArray6lengthGiE(self) {
  return self.length;
}
function _M0IPC16option6OptionPB2Eq5equalGcE(self, other) {
  if (self === -1) {
    return other === -1;
  } else {
    const _Some = self;
    const _x = _Some;
    if (other === -1) {
      return false;
    } else {
      const _Some$2 = other;
      const _y = _Some$2;
      return _x === _y;
    }
  }
}
function _M0MPC16option6Option6unwrapGRPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueEE(self) {
  if (self === undefined) {
    return $panic();
  } else {
    const _Some = self;
    return _Some;
  }
}
function _M0MPC15array5Array31unsafe__make__and__blit_2einnerGsE(src, allocate_len, len, src_offset, dst_offset) {
  return new _M0TPB5ArrayGsE(_M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(src, allocate_len, len, src_offset, dst_offset), allocate_len);
}
function _M0FPB21calc__grow__threshold(capacity) {
  if (16 === 0) {
    $panic();
  }
  const _tmp = Math.imul(capacity / 16 | 0, 13) | 0;
  if (16 === 0) {
    $panic();
  }
  if (16 === 0) {
    $panic();
  }
  return _tmp + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGssE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGsiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsiE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGUcibEiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGUcibEiE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGsbE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsbE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPC13int3Int3max(self, other) {
  return self > other ? self : other;
}
function _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGUcibEiE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGssE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGsiE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGUcibEiE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGsbE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGssE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGsiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGUcibEiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGUcibEiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGUcibEiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGsbE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsbE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsbE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGssE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGssE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGUcibEiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGUcibEiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGUcibEiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGUcibEiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsbE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsbE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsbE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsbE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGssE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGssE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGUcibEiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGUcibEiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsbE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsbE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGssE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsiE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGUcibEiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGUcibEiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGUcibEiE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGUcibEiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _M0IPC15tuple6Tuple3PB2Eq5equalGcibE(_curr_entry.key, key)) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGUcibEiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGUcibEiE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGUcibEiE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGUcibEiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark9JsonValueE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9JsonValueE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsbE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsbE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsbE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsbE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark9TomlValueE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9TomlValueE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark9TomlValueE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark7LinkRefE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark7LinkRefE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP212yuxuan_2dfan8moonmark7LinkRefE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGssE(self, key, value) {
  _M0MPB3Map15set__with__hashGssE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsiE(self, key, value) {
  _M0MPB3Map15set__with__hashGsiE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPC14json4JsonE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGUcibEiE(self, key, value) {
  _M0MPB3Map15set__with__hashGUcibEiE(self, key, value, _M0IP016_24default__implPB4Hash4hashGUcibEE(key));
}
function _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9JsonValueE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark9JsonValueE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsbE(self, key, value) {
  _M0MPB3Map15set__with__hashGsbE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark9TomlValueE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark7LinkRefE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP212yuxuan_2dfan8moonmark7LinkRefE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3MapGssE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGssE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsiE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPC14json4JsonE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPC14json4JsonE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGUcibEiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGUcibEiE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGUcibEiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9JsonValueE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9JsonValueE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsbE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsbE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsbE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark7LinkRefE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark7LinkRefE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGssE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsiE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGUcibEiE(self, key) {
  const hash = _M0IP016_24default__implPB4Hash4hashGUcibEE(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _M0IPC15tuple6Tuple3PB2Eq5equalGcibE(_entry.key, key)) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark7LinkRefE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map2atGsiE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      $panic();
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i <= _entry.psl) {
        _tmp = i + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      } else {
        $panic();
      }
    }
    continue;
  }
}
function _M0MPB3Map8containsGsiE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map8containsGssE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map8containsGsRP212yuxuan_2dfan8moonmark9TomlValueE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map8containsGsbE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map8containsGsRP212yuxuan_2dfan8moonmark7LinkRefE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map6lengthGssE(self) {
  return self.size;
}
function _M0MPB3Map9is__emptyGsRPC14json4JsonE(self) {
  return self.size === 0;
}
function _M0MPB3Map4iterGsRPC14json4JsonE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4keysGssE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGssEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return _key;
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPC15array5Array9is__emptyGRPC14json4JsonE(self) {
  return self.len === 0;
}
function _M0MPC13int3Int8to__char(self) {
  _L: {
    if (self >= 0 && self <= 55295) {
      break _L;
    } else {
      if (self >= 57344 && self <= 1114111) {
        break _L;
      } else {
        return -1;
      }
    }
  }
  return self;
}
function _M0MPC14byte4Byte9to__int64(self) {
  return BigInt.asUintN(64, BigInt(self));
}
function _M0MPB6Hasher13combine__bool(self, value) {
  _M0MPB6Hasher13combine__uint(self, value ? 1 : 0);
}
function _M0MPB6Hasher13combine__char(self, value) {
  _M0MPB6Hasher13combine__uint(self, _M0MPC14char4Char8to__uint(value));
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = _M0FPB13consume4__acc(acc, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0IPC13int3IntPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher12combine__int(hasher, self);
}
function _M0IPB7FailurePB4Show6output(self, logger) {
  const _Failure = self;
  const _msg = _Failure._0;
  logger.method_table.method_0(logger.self, "Failure: ");
  logger.method_table.method_0(logger.self, _msg);
}
function _M0MPC16double6Double7is__nan(self) {
  return self !== self;
}
function _M0MPC16double6Double10is__finite(self) {
  return self >= _M0FPB18double__min__value && self <= _M0FPB18double__max__value;
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0MPC15array5Array2atGUiiEE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGcE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGcE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGiE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGiE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGbE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGbE(self)[index] : $panic();
}
function _M0IPC14char4CharPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher13combine__char(hasher, self);
}
function _M0MPC14char4Char22is__ascii__punctuation(self) {
  return self >= 33 && self <= 47 ? true : self >= 58 && self <= 64 ? true : self >= 91 && self <= 96 ? true : self >= 123 && self <= 126;
}
function _M0MPC14char4Char20to__ascii__lowercase(self) {
  if (_M0MPC14char4Char20is__ascii__uppercase(self)) {
    return self + 32 | 0;
  }
  return self;
}
function _M0IPC14bool4BoolPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher13combine__bool(hasher, self);
}
function _M0FPB7minimum(x, y) {
  return x > y ? y : x;
}
function _M0MPC15array12MutArrayView4swapGsE(arr, i, j) {
  const temp = arr.buf[arr.start + i | 0];
  arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
  arr.buf[arr.start + j | 0] = temp;
}
function _M0MPC15array12MutArrayView5sliceGsE(arr, start, end) {
  const _bind = arr.end - arr.start | 0;
  if (start < 0 || (start > end || end > _bind)) {
    $panic();
  }
  return new _M0TPB12MutArrayViewGsE(arr.buf, start + arr.start | 0, end + arr.start | 0);
}
function _M0MPC15array5Array28unsafe__truncate__to__lengthGRP212yuxuan_2dfan8moonmark5DelimE(self, new_len) {
  if (new_len <= self.len) {
    self.len = new_len;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self, index) {
  if (index >= 0 && index < self.len) {
    const value = self.buf[index];
    _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(_M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self), index, _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self), index + 1 | 0, (self.len - index | 0) - 1 | 0);
    _M0MPC15array5Array28unsafe__truncate__to__lengthGRP212yuxuan_2dfan8moonmark5DelimE(self, self.len - 1 | 0);
    return value;
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "index out of bounds: the len is from 0 to ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, " but the index is ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, index);
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPC15array5Array3setGcE(self, index, value) {
  const len = self.len;
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGcE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self, index, value) {
  const len = self.len;
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array3setGiE(self, index, value) {
  const len = self.len;
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGiE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array12MutArrayView14rev__in__placeGsE(arr) {
  const len = arr.end - arr.start | 0;
  if (2 === 0) {
    $panic();
  }
  const mid_len = len / 2 | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < mid_len) {
      const j = (len - i | 0) - 1 | 0;
      const temp = arr.buf[arr.start + i | 0];
      arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
      arr.buf[arr.start + j | 0] = temp;
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB17fixed__get__limit(len) {
  let _tmp = len;
  let _tmp$2 = 0;
  while (true) {
    const len$2 = _tmp;
    const limit = _tmp$2;
    if (len$2 > 0) {
      if (2 === 0) {
        $panic();
      }
      _tmp = len$2 / 2 | 0;
      _tmp$2 = limit + 1 | 0;
      continue;
    } else {
      return limit;
    }
  }
}
function _M0FPB23fixed__bubble__sort__byGsE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      let _tmp$2 = i;
      while (true) {
        const j = _tmp$2;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGsE(arr, j, j - 1 | 0);
          _tmp$2 = j - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB24fixed__choose__pivot__byN7sort__2S2512GsE(_env, a, b) {
  const swaps = _env._2;
  const cmp = _env._1;
  const arr = _env._0;
  if (cmp(arr.buf[arr.start + a | 0], arr.buf[arr.start + b | 0]) > 0) {
    _M0MPC15array12MutArrayView4swapGsE(arr, a, b);
    swaps.val = swaps.val + 1 | 0;
    return;
  } else {
    return;
  }
}
function _M0FPB24fixed__choose__pivot__byN7sort__3S2513GsE(_env, a, b, c) {
  _M0FPB24fixed__choose__pivot__byN7sort__2S2512GsE(_env, a, b);
  _M0FPB24fixed__choose__pivot__byN7sort__2S2512GsE(_env, b, c);
  _M0FPB24fixed__choose__pivot__byN7sort__2S2512GsE(_env, a, b);
}
function _M0FPB24fixed__choose__pivot__byGsE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const swaps = new _M0TPB8MutLocalGiE(0);
  if (4 === 0) {
    $panic();
  }
  const b = Math.imul(len / 4 | 0, 2) | 0;
  if (len >= 8) {
    if (4 === 0) {
      $panic();
    }
    const a = Math.imul(len / 4 | 0, 1) | 0;
    if (4 === 0) {
      $panic();
    }
    const c = Math.imul(len / 4 | 0, 3) | 0;
    const _env = { _0: arr, _1: cmp, _2: swaps };
    if (len > 50) {
      _M0FPB24fixed__choose__pivot__byN7sort__3S2513GsE(_env, a - 1 | 0, a, a + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S2513GsE(_env, b - 1 | 0, b, b + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S2513GsE(_env, c - 1 | 0, c, c + 1 | 0);
    }
    _M0FPB24fixed__choose__pivot__byN7sort__3S2513GsE(_env, a, b, c);
  }
  if (swaps.val === 12) {
    _M0MPC15array12MutArrayView14rev__in__placeGsE(arr);
    return { _0: (len - b | 0) - 1 | 0, _1: true };
  } else {
    return { _0: b, _1: swaps.val === 0 };
  }
}
function _M0FPB21fixed__sift__down__byGsE(arr, index, cmp) {
  const len = arr.end - arr.start | 0;
  let _tmp = index;
  let _tmp$2 = (Math.imul(index, 2) | 0) + 1 | 0;
  while (true) {
    const index$2 = _tmp;
    const child = _tmp$2;
    if (child < len) {
      const child$2 = (child + 1 | 0) < len && cmp(arr.buf[arr.start + child | 0], arr.buf[arr.start + (child + 1 | 0) | 0]) < 0 ? child + 1 | 0 : child;
      if (cmp(arr.buf[arr.start + index$2 | 0], arr.buf[arr.start + child$2 | 0]) >= 0) {
        return undefined;
      }
      _M0MPC15array12MutArrayView4swapGsE(arr, index$2, child$2);
      _tmp = child$2;
      _tmp$2 = (Math.imul(child$2, 2) | 0) + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB21fixed__heap__sort__byGsE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  if (2 === 0) {
    $panic();
  }
  const _bind = len / 2 | 0;
  let _tmp = _bind - 1 | 0;
  let _tmp$2 = _bind > 0;
  while (true) {
    const i = _tmp;
    const _more = _tmp$2;
    if (_more) {
      _M0FPB21fixed__sift__down__byGsE(arr, i, cmp);
      _tmp = i - 1 | 0;
      _tmp$2 = i > 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = len - 1 | 0;
  let _tmp$4 = len > 1;
  while (true) {
    const i = _tmp$3;
    const _more = _tmp$4;
    if (_more) {
      _M0MPC15array12MutArrayView4swapGsE(arr, 0, i);
      _M0FPB21fixed__sift__down__byGsE(_M0MPC15array12MutArrayView5sliceGsE(arr, 0, i), 0, cmp);
      _tmp$3 = i - 1 | 0;
      _tmp$4 = i > 1;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB20fixed__partition__byGsE(arr, cmp, pivot_index) {
  _M0MPC15array12MutArrayView4swapGsE(arr, pivot_index, (arr.end - arr.start | 0) - 1 | 0);
  const pivot = arr.buf[arr.start + ((arr.end - arr.start | 0) - 1 | 0) | 0];
  const _bind = (arr.end - arr.start | 0) - 1 | 0;
  let _tmp = 0;
  let _tmp$2 = 0;
  let _tmp$3 = true;
  while (true) {
    const j = _tmp;
    const i = _tmp$2;
    const partitioned = _tmp$3;
    if (j < _bind) {
      if (cmp(arr.buf[arr.start + j | 0], pivot) < 0) {
        if (i !== j) {
          _M0MPC15array12MutArrayView4swapGsE(arr, i, j);
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          _tmp$3 = false;
          continue;
        } else {
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          continue;
        }
      } else {
        _tmp = j + 1 | 0;
        continue;
      }
    } else {
      _M0MPC15array12MutArrayView4swapGsE(arr, i, (arr.end - arr.start | 0) - 1 | 0);
      return { _0: i, _1: partitioned };
    }
  }
}
function _M0FPB28fixed__try__bubble__sort__byGsE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp;
    const tries = _tmp$2;
    if (i < _bind) {
      let sorted;
      let _tmp$3 = i;
      let _tmp$4 = true;
      while (true) {
        const j = _tmp$3;
        const sorted$2 = _tmp$4;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGsE(arr, j, j - 1 | 0);
          _tmp$3 = j - 1 | 0;
          _tmp$4 = false;
          continue;
        } else {
          sorted = sorted$2;
          break;
        }
      }
      if (!sorted) {
        const tries$2 = tries + 1 | 0;
        if (tries$2 > 8) {
          return false;
        }
        _tmp = i + 1 | 0;
        _tmp$2 = tries$2;
        continue;
      } else {
        _tmp = i + 1 | 0;
        continue;
      }
    } else {
      return true;
    }
  }
}
function _M0FPB22fixed__quick__sort__byGsE(arr, cmp, pred, limit) {
  let _tmp = limit;
  let _tmp$2 = arr;
  let _tmp$3 = pred;
  let _tmp$4 = true;
  let _tmp$5 = true;
  while (true) {
    const limit$2 = _tmp;
    const arr$2 = _tmp$2;
    const pred$2 = _tmp$3;
    const was_partitioned = _tmp$4;
    const balanced = _tmp$5;
    const len = arr$2.end - arr$2.start | 0;
    if (len <= 16) {
      if (len >= 2) {
        _M0FPB23fixed__bubble__sort__byGsE(arr$2, cmp);
      }
      return undefined;
    }
    if (limit$2 === 0) {
      _M0FPB21fixed__heap__sort__byGsE(arr$2, cmp);
      return undefined;
    }
    const _bind = _M0FPB24fixed__choose__pivot__byGsE(arr$2, cmp);
    const _pivot_index = _bind._0;
    const _likely_sorted = _bind._1;
    if (was_partitioned && (balanced && _likely_sorted)) {
      if (_M0FPB28fixed__try__bubble__sort__byGsE(arr$2, cmp)) {
        return undefined;
      }
    }
    const _bind$2 = _M0FPB20fixed__partition__byGsE(arr$2, cmp, _pivot_index);
    const _pivot = _bind$2._0;
    const _partitioned = _bind$2._1;
    const _tmp$6 = _M0FPB7minimum(_pivot, len - _pivot | 0);
    if (8 === 0) {
      $panic();
    }
    const balanced$2 = _tmp$6 >= (len / 8 | 0);
    const limit$3 = !balanced$2 ? limit$2 - 1 | 0 : limit$2;
    if (pred$2 === undefined) {
    } else {
      const _Some = pred$2;
      const _p = _Some;
      if (cmp(_p, arr$2.buf[arr$2.start + _pivot | 0]) === 0) {
        let i;
        let _tmp$7 = _pivot;
        while (true) {
          const i$2 = _tmp$7;
          if (i$2 < len && cmp(_p, arr$2.buf[arr$2.start + i$2 | 0]) === 0) {
            _tmp$7 = i$2 + 1 | 0;
            continue;
          } else {
            i = i$2;
            break;
          }
        }
        _tmp = limit$3;
        _tmp$2 = _M0MPC15array12MutArrayView5sliceGsE(arr$2, i, len);
        _tmp$4 = _partitioned;
        _tmp$5 = balanced$2;
        continue;
      }
    }
    const left = _M0MPC15array12MutArrayView5sliceGsE(arr$2, 0, _pivot);
    const right = _M0MPC15array12MutArrayView5sliceGsE(arr$2, _pivot + 1 | 0, len);
    if ((left.end - left.start | 0) < (right.end - right.start | 0)) {
      _M0FPB22fixed__quick__sort__byGsE(left, cmp, pred$2, limit$3);
      _tmp = limit$3;
      _tmp$2 = right;
      _tmp$3 = arr$2.buf[arr$2.start + _pivot | 0];
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    } else {
      _M0FPB22fixed__quick__sort__byGsE(right, cmp, arr$2.buf[arr$2.start + _pivot | 0], limit$3);
      _tmp = limit$3;
      _tmp$2 = left;
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    }
  }
}
function _M0MPC15array12MutArrayView8sort__byGsE(self, cmp) {
  _M0FPB22fixed__quick__sort__byGsE(self, cmp, undefined, _M0FPB17fixed__get__limit(self.end - self.start | 0));
}
function _M0MPC15array5Array8sort__byGsE(self, cmp) {
  const _bind = self.len;
  _M0MPC15array12MutArrayView8sort__byGsE(new _M0TPB12MutArrayViewGsE(self.buf, 0, _bind), cmp);
}
function _M0MPC15array5Array3popGcE(self) {
  const len = self.len;
  if (len === 0) {
    return -1;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGRPC14json10WriteFrameE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGbE(self) {
  const len = self.len;
  if (len === 0) {
    return -1;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array6insertGRP212yuxuan_2dfan8moonmark6InlineE(self, index, value) {
  if (index >= 0 && index <= self.len) {
    if (self.len === _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self).length) {
      _M0MPC15array5Array7reallocGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self, self.len + 1 | 0);
    }
    _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(_M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self), index + 1 | 0, _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self), index, self.len - index | 0);
    const length = self.len;
    self.buf[index] = value;
    self.len = length + 1 | 0;
    return;
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "index out of bounds: the len is from 0 to ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, " but the index is ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, index);
    $panic(_M0MPB13StringBuilder10to__string(_string_builder));
    return;
  }
}
function _M0IPC15array5ArrayPB3Add3addGsE(self, other) {
  const len_self = self.len;
  const len_other = other.len;
  if (len_self === 0) {
    return _M0MPC15array5Array31unsafe__make__and__blit_2einnerGsE(_M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(other), len_other, len_other, 0, 0);
  } else {
    const result = _M0MPC15array5Array31unsafe__make__and__blit_2einnerGsE(_M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self), len_self + len_other | 0, len_self, 0, 0);
    _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(_M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(result), len_self, _M0MPC15array5Array6bufferGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(other), 0, len_other);
    return result;
  }
}
function _M0MPC15array5Array8containsGsE(self, value) {
  const _bind = self.len;
  const _bind$2 = self.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const v = _bind$2[_];
      if (v === value) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function _M0FPC28internal7strconv9base__errGUiRPC16string10StringViewbEE() {
  return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv14base__err__str));
}
function _M0FPC28internal7strconv25check__and__consume__base(view, base) {
  if (base === 0) {
    _L: {
      let rest;
      _L$2: {
        let rest$2;
        _L$3: {
          let rest$3;
          _L$4: {
            if ((view.end - view.start | 0) >= 2) {
              const _x = view.str.charCodeAt(view.start);
              if (_x === 48) {
                const _x$2 = view.str.charCodeAt(view.start + 1 | 0);
                switch (_x$2) {
                  case 120: {
                    const _x$3 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$3 = _x$3;
                    break _L$4;
                  }
                  case 88: {
                    const _x$4 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$3 = _x$4;
                    break _L$4;
                  }
                  case 111: {
                    const _x$5 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$2 = _x$5;
                    break _L$3;
                  }
                  case 79: {
                    const _x$6 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$2 = _x$6;
                    break _L$3;
                  }
                  case 98: {
                    const _x$7 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest = _x$7;
                    break _L$2;
                  }
                  case 66: {
                    const _x$8 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest = _x$8;
                    break _L$2;
                  }
                  default: {
                    break _L;
                  }
                }
              } else {
                break _L;
              }
            } else {
              break _L;
            }
          }
          return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 16, _1: rest$3, _2: true });
        }
        return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 8, _1: rest$2, _2: true });
      }
      return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 2, _1: rest, _2: true });
    }
    return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 10, _1: view, _2: false });
  } else {
    _L: {
      let rest;
      _L$2: {
        let rest$2;
        _L$3: {
          let rest$3;
          _L$4: {
            if ((view.end - view.start | 0) >= 2) {
              const _x = view.str.charCodeAt(view.start);
              if (_x === 48) {
                const _x$2 = view.str.charCodeAt(view.start + 1 | 0);
                switch (_x$2) {
                  case 120: {
                    const _x$3 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 16) {
                      rest$3 = _x$3;
                      break _L$4;
                    } else {
                      break _L;
                    }
                  }
                  case 88: {
                    const _x$4 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 16) {
                      rest$3 = _x$4;
                      break _L$4;
                    } else {
                      break _L;
                    }
                  }
                  case 111: {
                    const _x$5 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 8) {
                      rest$2 = _x$5;
                      break _L$3;
                    } else {
                      break _L;
                    }
                  }
                  case 79: {
                    const _x$6 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 8) {
                      rest$2 = _x$6;
                      break _L$3;
                    } else {
                      break _L;
                    }
                  }
                  case 98: {
                    const _x$7 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 2) {
                      rest = _x$7;
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  case 66: {
                    const _x$8 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 2) {
                      rest = _x$8;
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  default: {
                    break _L;
                  }
                }
              } else {
                break _L;
              }
            } else {
              break _L;
            }
          }
          return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 16, _1: rest$3, _2: true });
        }
        return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 8, _1: rest$2, _2: true });
      }
      return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 2, _1: rest, _2: true });
    }
    return base >= 2 && base <= 36 ? new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: base, _1: view, _2: false }) : _M0FPC28internal7strconv9base__errGUiRPC16string10StringViewbEE();
  }
}
function _M0FPC28internal7strconv10range__errGuE() {
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv15range__err__str));
}
function _M0FPC28internal7strconv11syntax__errGlE() {
  return new _M0DTPC16result6ResultGlRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGiE() {
  return new _M0DTPC16result6ResultGiRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGORPC28internal7strconv6NumberE() {
  return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGdE() {
  return new _M0DTPC16result6ResultGdRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGuE() {
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(self, init, f) {
  let _tmp = self;
  let _tmp$2 = init;
  let _tmp$3 = 0;
  while (true) {
    const str = _tmp;
    const ret = _tmp$2;
    const len = _tmp$3;
    _L: {
      if ((str.end - str.start | 0) >= 1) {
        const _x = str.str.charCodeAt(str.start);
        if (_x >= 48 && _x <= 57) {
          const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          _tmp = _x$2;
          _tmp$2 = f(_x - 48 | 0, ret);
          _tmp$3 = len + 1 | 0;
          continue;
        } else {
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            _tmp = _x$2;
            continue;
          } else {
            break _L;
          }
        }
      } else {
        break _L;
      }
    }
    return { _0: str, _1: ret, _2: len };
  }
}
function _M0FPC28internal7strconv13parse__digits(s, x) {
  return _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(s, x, (digit, acc) => BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + BigInt.asUintN(64, BigInt(digit >>> 0))));
}
function _M0FPC28internal7strconv20try__parse__19digits(s, x) {
  let _tmp = s;
  let _tmp$2 = x;
  let _tmp$3 = 0;
  while (true) {
    const s$2 = _tmp;
    const x$2 = _tmp$2;
    const len = _tmp$3;
    let s$3;
    _L: {
      if ((s$2.end - s$2.start | 0) >= 1) {
        const _x = s$2.str.charCodeAt(s$2.start);
        if (_x >= 48 && _x <= 57) {
          const _x$2 = new _M0TPC16string10StringView(s$2.str, s$2.start + 1 | 0, s$2.end);
          if (BigInt.asUintN(64, x$2) < BigInt.asUintN(64, _M0FPC28internal7strconv17min__19digit__int)) {
            _tmp = _x$2;
            _tmp$2 = BigInt.asUintN(64, BigInt.asUintN(64, x$2 * 10n) + BigInt.asUintN(64, BigInt((_x - 48 | 0) >>> 0)));
            _tmp$3 = len + 1 | 0;
            continue;
          } else {
            s$3 = s$2;
            break _L;
          }
        } else {
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(s$2.str, s$2.start + 1 | 0, s$2.end);
            _tmp = _x$2;
            continue;
          } else {
            s$3 = s$2;
            break _L;
          }
        }
      } else {
        s$3 = s$2;
        break _L;
      }
    }
    return { _0: s$3, _1: x$2, _2: len };
  }
}
function _M0FPC28internal7strconv17parse__scientific(s) {
  let s$2 = s;
  let neg_exp = false;
  let rest;
  let ch;
  _L: {
    _L$2: {
      const _bind = s$2;
      if ((_bind.end - _bind.start | 0) >= 1) {
        const _x = _bind.str.charCodeAt(_bind.start);
        switch (_x) {
          case 43: {
            const _x$2 = new _M0TPC16string10StringView(_bind.str, _bind.start + 1 | 0, _bind.end);
            rest = _x$2;
            ch = _x;
            break _L$2;
          }
          case 45: {
            const _x$3 = new _M0TPC16string10StringView(_bind.str, _bind.start + 1 | 0, _bind.end);
            rest = _x$3;
            ch = _x;
            break _L$2;
          }
        }
      }
      break _L;
    }
    neg_exp = ch === 45;
    s$2 = rest;
  }
  _L$2: {
    const _bind = s$2;
    if ((_bind.end - _bind.start | 0) >= 1) {
      const _x = _bind.str.charCodeAt(_bind.start);
      if (_x >= 48 && _x <= 57) {
        const _bind$2 = _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(s$2, _M0FPC28internal7strconv17parse__scientificN8exp__numS2778, (digit, exp_num) => BigInt.asIntN(64, exp_num) < BigInt.asIntN(64, 65536n) ? BigInt.asUintN(64, BigInt.asUintN(64, 10n * exp_num) + BigInt.asUintN(64, BigInt(digit))) : exp_num);
        const _s = _bind$2._0;
        const _exp_num = _bind$2._1;
        return neg_exp ? { _0: _s, _1: BigInt.asUintN(64, -_exp_num) } : { _0: _s, _1: _exp_num };
      } else {
        break _L$2;
      }
    } else {
      break _L$2;
    }
  }
  return undefined;
}
function _M0FPC28internal7strconv13parse__number(s) {
  let s$2;
  let negative;
  _L: {
    let rest;
    _L$2: {
      if ((s.end - s.start | 0) >= 1) {
        const _x = s.str.charCodeAt(s.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(s.str, s.start + 1 | 0, s.end);
            s$2 = _x$2;
            negative = true;
            break _L;
          }
          case 43: {
            const _x$3 = new _M0TPC16string10StringView(s.str, s.start + 1 | 0, s.end);
            rest = _x$3;
            break _L$2;
          }
          default: {
            rest = s;
            break _L$2;
          }
        }
      } else {
        rest = s;
        break _L$2;
      }
    }
    s$2 = rest;
    negative = false;
    break _L;
  }
  if (_M0MPC16string10StringView9is__empty(s$2)) {
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
  }
  const _bind = _M0FPC28internal7strconv13parse__digits(s$2, 0n);
  const _s = _bind._0;
  const _mantissa = _bind._1;
  const _consumed = _bind._2;
  let mantissa = _mantissa;
  let s$3 = _s;
  let n_digits = _consumed;
  let n_after_dot = 0;
  let exponent = 0n;
  const _bind$2 = s$3;
  if ((_bind$2.end - _bind$2.start | 0) >= 1) {
    const _x = _bind$2.str.charCodeAt(_bind$2.start);
    if (_x === 46) {
      const _x$2 = new _M0TPC16string10StringView(_bind$2.str, _bind$2.start + 1 | 0, _bind$2.end);
      s$3 = _x$2;
      const _bind$3 = _M0FPC28internal7strconv13parse__digits(s$3, mantissa);
      const _new_s = _bind$3._0;
      const _new_mantissa = _bind$3._1;
      const _consumed_digit = _bind$3._2;
      s$3 = _new_s;
      mantissa = _new_mantissa;
      n_after_dot = _consumed_digit;
      exponent = BigInt.asUintN(64, -BigInt.asUintN(64, BigInt(n_after_dot)));
    }
  }
  n_digits = n_digits + n_after_dot | 0;
  if (n_digits === 0) {
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
  }
  let exp_number = 0n;
  let rest;
  _L$2: {
    _L$3: {
      const _bind$3 = s$3;
      if ((_bind$3.end - _bind$3.start | 0) >= 1) {
        const _x = _bind$3.str.charCodeAt(_bind$3.start);
        switch (_x) {
          case 101: {
            const _x$2 = new _M0TPC16string10StringView(_bind$3.str, _bind$3.start + 1 | 0, _bind$3.end);
            rest = _x$2;
            break _L$3;
          }
          case 69: {
            const _x$3 = new _M0TPC16string10StringView(_bind$3.str, _bind$3.start + 1 | 0, _bind$3.end);
            rest = _x$3;
            break _L$3;
          }
        }
      }
      break _L$2;
    }
    const _bind$3 = _M0FPC28internal7strconv17parse__scientific(rest);
    let _bind$4;
    if (_bind$3 === undefined) {
      return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
    } else {
      const _Some = _bind$3;
      _bind$4 = _Some;
    }
    const _new_s = _bind$4._0;
    const _exp_number_val = _bind$4._1;
    s$3 = _new_s;
    exp_number = _exp_number_val;
    exponent = BigInt.asUintN(64, exponent + exp_number);
  }
  const _bind$3 = s$3;
  if ((_bind$3.end - _bind$3.start | 0) === 0) {
    if (n_digits <= 19) {
      return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(new _M0TPC28internal7strconv6Number(exponent, mantissa, negative, false));
    }
    n_digits = n_digits - 19 | 0;
    let many_digits = false;
    let _tmp = s.str;
    let _tmp$2 = s.start;
    let _tmp$3 = s.end;
    _L$3: while (true) {
      const s_str = _tmp;
      const s_start = _tmp$2;
      const s_end = _tmp$3;
      _L$4: {
        let rest$2;
        let ch;
        _L$5: {
          if ((s_end - s_start | 0) >= 1) {
            const _x = s_str.charCodeAt(s_start);
            switch (_x) {
              case 48: {
                const _x$2 = new _M0TPC16string10StringView(s_str, s_start + 1 | 0, s_end);
                rest$2 = _x$2;
                ch = _x;
                break _L$5;
              }
              case 46: {
                const _x$3 = new _M0TPC16string10StringView(s_str, s_start + 1 | 0, s_end);
                rest$2 = _x$3;
                ch = _x;
                break _L$5;
              }
              default: {
                break _L$4;
              }
            }
          } else {
            break _L$4;
          }
        }
        const _tmp$4 = n_digits;
        if (2 === 0) {
          $panic();
        }
        n_digits = _tmp$4 - ((ch - 46 | 0) / 2 | 0) | 0;
        _tmp = rest$2.str;
        _tmp$2 = rest$2.start;
        _tmp$3 = rest$2.end;
        continue;
      }
      break;
    }
    if (n_digits > 0) {
      many_digits = true;
      mantissa = 0n;
      const _bind$4 = _M0FPC28internal7strconv20try__parse__19digits(s, mantissa);
      const _s$2 = _bind$4._0;
      const _new_mantissa = _bind$4._1;
      const _consumed_digit = _bind$4._2;
      mantissa = _new_mantissa;
      let _tmp$4;
      if (BigInt.asUintN(64, mantissa) >= BigInt.asUintN(64, _M0FPC28internal7strconv17min__19digit__int)) {
        _tmp$4 = _consumed_digit;
      } else {
        if (_M0MPC16string6String24char__length__ge_2einner(_s$2.str, 1, _s$2.start, _s$2.end)) {
          const _tmp$5 = _s$2.str;
          const _bind$5 = _M0MPC16string6String29offset__of__nth__char_2einner(_s$2.str, 1, _s$2.start, _s$2.end);
          let _tmp$6;
          if (_bind$5 === undefined) {
            _tmp$6 = _s$2.end;
          } else {
            const _Some = _bind$5;
            _tmp$6 = _Some;
          }
          const _x = new _M0TPC16string10StringView(_tmp$5, _tmp$6, _s$2.end);
          const _bind$6 = _M0FPC28internal7strconv20try__parse__19digits(_x, mantissa);
          const _new_mantissa$2 = _bind$6._1;
          const _consumed_digit$2 = _bind$6._2;
          mantissa = _new_mantissa$2;
          _tmp$4 = _consumed_digit$2;
        } else {
          return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
        }
      }
      exponent = BigInt.asUintN(64, BigInt(_tmp$4));
      exponent = BigInt.asUintN(64, exponent + exp_number);
    }
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(new _M0TPC28internal7strconv6Number(exponent, mantissa, negative, many_digits));
  } else {
    return _M0FPC28internal7strconv11syntax__errGORPC28internal7strconv6NumberE();
  }
}
function _M0FPC28internal7strconv15parse__inf__nan(rest) {
  let pos;
  let rest$2;
  _L: {
    let rest$3;
    _L$2: {
      if ((rest.end - rest.start | 0) >= 1) {
        const _x = rest.str.charCodeAt(rest.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(rest.str, rest.start + 1 | 0, rest.end);
            pos = false;
            rest$2 = _x$2;
            break _L;
          }
          case 43: {
            const _x$3 = new _M0TPC16string10StringView(rest.str, rest.start + 1 | 0, rest.end);
            rest$3 = _x$3;
            break _L$2;
          }
          default: {
            rest$3 = rest;
            break _L$2;
          }
        }
      } else {
        rest$3 = rest;
        break _L$2;
      }
    }
    pos = true;
    rest$2 = rest$3;
    break _L;
  }
  let _cursor_305 = 0;
  const _input_end_307 = rest$2.end - rest$2.start | 0;
  let _accept_state_308 = -1;
  let _match_end_309 = -1;
  let _labelled_block_result;
  _L$2: {
    let _labelled_block_result$2;
    _L$3: {
      if ((_cursor_305 + 2 | 0) < _input_end_307) {
        let _labelled_block_result$3;
        _L$4: {
          let _labelled_block_result$4;
          _L$5: {
            const _next_char_330 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_330 < 79) {
              if (_next_char_330 < 74) {
                if (_next_char_330 < 73) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$3 = undefined;
                  break _L$4;
                }
              } else {
                if (_next_char_330 > 77) {
                  _labelled_block_result$4 = undefined;
                  break _L$5;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            } else {
              if (_next_char_330 > 104) {
                if (_next_char_330 < 110) {
                  if (_next_char_330 < 106) {
                    _labelled_block_result$3 = undefined;
                    break _L$4;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  if (_next_char_330 > 110) {
                    _labelled_block_result = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  }
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          let _labelled_block_result$5;
          _L$6: {
            const _next_char_328 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_328 < 66) {
              if (_next_char_328 < 65) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$5 = undefined;
                break _L$6;
              }
            } else {
              if (_next_char_328 > 96) {
                if (_next_char_328 < 98) {
                  _labelled_block_result$5 = undefined;
                  break _L$6;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          let _labelled_block_result$6;
          _L$7: {
            const _next_char_326 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_326 < 79) {
              if (_next_char_326 < 78) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$6 = undefined;
                break _L$7;
              }
            } else {
              if (_next_char_326 > 109) {
                if (_next_char_326 < 111) {
                  _labelled_block_result$6 = undefined;
                  break _L$7;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          if (_cursor_305 < _input_end_307) {
            _labelled_block_result = undefined;
            break _L$2;
          } else {
            _accept_state_308 = 0;
            _match_end_309 = _cursor_305;
            _labelled_block_result = undefined;
            break _L$2;
          }
        }
        let _labelled_block_result$4;
        _L$5: {
          const _next_char_324 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
          _cursor_305 = _cursor_305 + 1 | 0;
          if (_next_char_324 < 79) {
            if (_next_char_324 < 78) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$4 = undefined;
              break _L$5;
            }
          } else {
            if (_next_char_324 > 109) {
              if (_next_char_324 < 111) {
                _labelled_block_result$4 = undefined;
                break _L$5;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            } else {
              _labelled_block_result = undefined;
              break _L$2;
            }
          }
        }
        let _labelled_block_result$5;
        _L$6: {
          const _next_char_322 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
          _cursor_305 = _cursor_305 + 1 | 0;
          if (_next_char_322 < 71) {
            if (_next_char_322 < 70) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$5 = undefined;
              break _L$6;
            }
          } else {
            if (_next_char_322 > 101) {
              if (_next_char_322 < 103) {
                _labelled_block_result$5 = undefined;
                break _L$6;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            } else {
              _labelled_block_result = undefined;
              break _L$2;
            }
          }
        }
        if (_cursor_305 < _input_end_307) {
          let _labelled_block_result$6;
          _L$7: {
            const _next_char_320 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_320 < 74) {
              if (_next_char_320 < 73) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$6 = undefined;
                break _L$7;
              }
            } else {
              if (_next_char_320 > 104) {
                if (_next_char_320 < 106) {
                  _labelled_block_result$6 = undefined;
                  break _L$7;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          if ((_cursor_305 + 3 | 0) < _input_end_307) {
            let _labelled_block_result$7;
            _L$8: {
              const _next_char_318 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_318 < 79) {
                if (_next_char_318 < 78) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$7 = undefined;
                  break _L$8;
                }
              } else {
                if (_next_char_318 > 109) {
                  if (_next_char_318 < 111) {
                    _labelled_block_result$7 = undefined;
                    break _L$8;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$8;
            _L$9: {
              const _next_char_316 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_316 < 74) {
                if (_next_char_316 < 73) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$8 = undefined;
                  break _L$9;
                }
              } else {
                if (_next_char_316 > 104) {
                  if (_next_char_316 < 106) {
                    _labelled_block_result$8 = undefined;
                    break _L$9;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$9;
            _L$10: {
              const _next_char_314 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_314 < 85) {
                if (_next_char_314 < 84) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$9 = undefined;
                  break _L$10;
                }
              } else {
                if (_next_char_314 > 115) {
                  if (_next_char_314 < 117) {
                    _labelled_block_result$9 = undefined;
                    break _L$10;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$10;
            _L$11: {
              const _next_char_312 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_312 < 90) {
                if (_next_char_312 < 89) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$10 = undefined;
                  break _L$11;
                }
              } else {
                if (_next_char_312 > 120) {
                  if (_next_char_312 < 122) {
                    _labelled_block_result$10 = undefined;
                    break _L$11;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            if (_cursor_305 < _input_end_307) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$2 = undefined;
              break _L$3;
            }
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        } else {
          _labelled_block_result$2 = undefined;
          break _L$3;
        }
      } else {
        _labelled_block_result = undefined;
        break _L$2;
      }
    }
    _accept_state_308 = 1;
    _match_end_309 = _cursor_305;
    _labelled_block_result = undefined;
    break _L$2;
  }
  const _bind = _accept_state_308;
  switch (_bind) {
    case 0: {
      return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double14not__a__number);
    }
    case 1: {
      return pos ? new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double8infinity) : new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double13neg__infinity);
    }
    default: {
      return _M0FPC28internal7strconv11syntax__errGdE();
    }
  }
}
function _M0FPC28internal7strconv12checked__mul(a, b) {
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 0n) || BigInt.asUintN(64, b) === BigInt.asUintN(64, 0n)) {
    return _M0FPC28internal7strconv12checked__mulN6constrS2906;
  }
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 1n)) {
    return b;
  }
  if (BigInt.asUintN(64, b) === BigInt.asUintN(64, 1n)) {
    return a;
  }
  if ($i64_clz(b) === 0 || $i64_clz(a) === 0) {
    return undefined;
  }
  if (b === 0n) {
    $panic();
  }
  const quotient = BigInt.asUintN(64, BigInt.asUintN(64, 18446744073709551615n) / BigInt.asUintN(64, b));
  if (BigInt.asUintN(64, a) > BigInt.asUintN(64, quotient)) {
    return undefined;
  }
  return BigInt.asUintN(64, a * b);
}
function _M0FPC28internal7strconv19overflow__threshold(base, neg) {
  if (!neg) {
    if (base === 10) {
      return 922337203685477581n;
    } else {
      if (base === 16) {
        return 576460752303423488n;
      } else {
        const _tmp = BigInt.asUintN(64, BigInt(base));
        if (_tmp === 0n) {
          $panic();
        }
        return BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asIntN(64, 9223372036854775807n) / BigInt.asIntN(64, _tmp)) + 1n);
      }
    }
  } else {
    if (base === 10) {
      return 17524406870024074036n;
    } else {
      if (base === 16) {
        return 17870283321406128128n;
      } else {
        const _tmp = BigInt.asUintN(64, BigInt(base));
        if (_tmp === 0n) {
          $panic();
        }
        return BigInt.asUintN(64, BigInt.asIntN(64, 9223372036854775808n) / BigInt.asIntN(64, _tmp));
      }
    }
  }
}
function _M0FPC28internal7strconv20parse__int64_2einner(str, radix) {
  if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(str, _M0FPC28internal7strconv20parse__int64_2einnerN6recordS2912)) {
    let neg;
    let rest;
    _L: {
      let rest$2;
      _L$2: {
        if ((str.end - str.start | 0) >= 1) {
          const _x = str.str.charCodeAt(str.start);
          switch (_x) {
            case 43: {
              const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
              neg = false;
              rest = _x$2;
              break _L;
            }
            case 45: {
              const _x$3 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
              neg = true;
              rest = _x$3;
              break _L;
            }
            default: {
              rest$2 = str;
              break _L$2;
            }
          }
        } else {
          rest$2 = str;
          break _L$2;
        }
      }
      neg = false;
      rest = rest$2;
      break _L;
    }
    const _bind = _M0FPC28internal7strconv25check__and__consume__base(rest, radix);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    const _num_base = _bind$2._0;
    const _rest = _bind$2._1;
    const _allow_underscore = _bind$2._2;
    const overflow_threshold = _M0FPC28internal7strconv19overflow__threshold(_num_base, neg);
    let has_digit;
    if ((_rest.end - _rest.start | 0) >= 1) {
      const _x = _rest.str.charCodeAt(_rest.start);
      if (_x >= 48 && _x <= 57) {
        has_digit = true;
      } else {
        if (_x >= 97 && _x <= 122) {
          has_digit = true;
        } else {
          if (_x >= 65 && _x <= 90) {
            has_digit = true;
          } else {
            if ((_rest.end - _rest.start | 0) >= 2) {
              if (_x === 95) {
                const _x$2 = _rest.str.charCodeAt(_rest.start + 1 | 0);
                has_digit = _x$2 >= 48 && _x$2 <= 57 ? true : _x$2 >= 97 && _x$2 <= 122 ? true : _x$2 >= 65 && _x$2 <= 90;
              } else {
                has_digit = false;
              }
            } else {
              has_digit = false;
            }
          }
        }
      }
    } else {
      has_digit = false;
    }
    if (has_digit) {
      let _break_value;
      _L$2: {
        let _tmp = _rest;
        let _tmp$2 = 0n;
        let _tmp$3 = _allow_underscore;
        while (true) {
          const rest$2 = _tmp;
          const acc = _tmp$2;
          const allow_underscore = _tmp$3;
          let acc$2;
          let rest$3;
          let c;
          _L$3: {
            _L$4: {
              if ((rest$2.end - rest$2.start | 0) === 1) {
                const _x = rest$2.str.charCodeAt(rest$2.start);
                if (_x === 95) {
                  const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                } else {
                  const _c = _M0MPC16string6String16unsafe__char__at(rest$2.str, _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 0, rest$2.start, rest$2.end));
                  const _tmp$4 = rest$2.str;
                  const _bind$3 = _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 1, rest$2.start, rest$2.end);
                  let _tmp$5;
                  if (_bind$3 === undefined) {
                    _tmp$5 = rest$2.end;
                  } else {
                    const _Some = _bind$3;
                    _tmp$5 = _Some;
                  }
                  const _x$2 = new _M0TPC16string10StringView(_tmp$4, _tmp$5, rest$2.end);
                  acc$2 = acc;
                  rest$3 = _x$2;
                  c = _c;
                  break _L$4;
                }
              } else {
                if ((rest$2.end - rest$2.start | 0) >= 1) {
                  const _x = rest$2.str.charCodeAt(rest$2.start);
                  if (_x === 95) {
                    if (allow_underscore === false) {
                      const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
                      if (_bind$3.$tag === 1) {
                        const _ok = _bind$3;
                        _ok._0;
                      } else {
                        return _bind$3;
                      }
                    } else {
                      const _x$2 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
                      _tmp = _x$2;
                      _tmp$3 = false;
                      continue;
                    }
                  } else {
                    const _c = _M0MPC16string6String16unsafe__char__at(rest$2.str, _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 0, rest$2.start, rest$2.end));
                    const _tmp$4 = rest$2.str;
                    const _bind$3 = _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 1, rest$2.start, rest$2.end);
                    let _tmp$5;
                    if (_bind$3 === undefined) {
                      _tmp$5 = rest$2.end;
                    } else {
                      const _Some = _bind$3;
                      _tmp$5 = _Some;
                    }
                    const _x$2 = new _M0TPC16string10StringView(_tmp$4, _tmp$5, rest$2.end);
                    acc$2 = acc;
                    rest$3 = _x$2;
                    c = _c;
                    break _L$4;
                  }
                } else {
                  _break_value = acc;
                  break _L$2;
                }
              }
              break _L$3;
            }
            const c$2 = c;
            let d;
            if (c$2 >= 48 && c$2 <= 57) {
              d = c$2 - 48 | 0;
            } else {
              if (c$2 >= 97 && c$2 <= 122) {
                d = c$2 + -87 | 0;
              } else {
                if (c$2 >= 65 && c$2 <= 90) {
                  d = c$2 + -55 | 0;
                } else {
                  const _bind$3 = _M0FPC28internal7strconv11syntax__errGiE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    d = _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              }
            }
            if (d < _num_base) {
              if (neg) {
                if (BigInt.asIntN(64, acc$2) >= BigInt.asIntN(64, overflow_threshold)) {
                  const next_acc = BigInt.asUintN(64, BigInt.asUintN(64, acc$2 * BigInt.asUintN(64, BigInt(_num_base))) - BigInt.asUintN(64, BigInt(d)));
                  if (BigInt.asIntN(64, next_acc) <= BigInt.asIntN(64, acc$2)) {
                    _tmp = rest$3;
                    _tmp$2 = next_acc;
                    _tmp$3 = true;
                    continue;
                  } else {
                    const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                    if (_bind$3.$tag === 1) {
                      const _ok = _bind$3;
                      _ok._0;
                    } else {
                      return _bind$3;
                    }
                  }
                } else {
                  const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              } else {
                if (BigInt.asIntN(64, acc$2) < BigInt.asIntN(64, overflow_threshold)) {
                  const next_acc = BigInt.asUintN(64, BigInt.asUintN(64, acc$2 * BigInt.asUintN(64, BigInt(_num_base))) + BigInt.asUintN(64, BigInt(d)));
                  if (BigInt.asIntN(64, next_acc) >= BigInt.asIntN(64, acc$2)) {
                    _tmp = rest$3;
                    _tmp$2 = next_acc;
                    _tmp$3 = true;
                    continue;
                  } else {
                    const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                    if (_bind$3.$tag === 1) {
                      const _ok = _bind$3;
                      _ok._0;
                    } else {
                      return _bind$3;
                    }
                  }
                } else {
                  const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              }
            } else {
              const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                return _bind$3;
              }
            }
          }
          continue;
        }
      }
      return new _M0DTPC16result6ResultGlRPC15error5ErrorE2Ok(_break_value);
    } else {
      return _M0FPC28internal7strconv11syntax__errGlE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGlE();
  }
}
function _M0FPC28internal7strconv17check__underscore(str) {
  if (_M0MPC16string10StringView20contains__code__unit(str, _M0MPC16uint166UInt166UInt16(95))) {
    let rest;
    if ((str.end - str.start | 0) >= 1) {
      const _x = str.str.charCodeAt(str.start);
      switch (_x) {
        case 43: {
          const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          rest = _x$2;
          break;
        }
        case 45: {
          const _x$3 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          rest = _x$3;
          break;
        }
        default: {
          rest = str;
        }
      }
    } else {
      rest = str;
    }
    let rest$2;
    let allow_underscore;
    let hex;
    _L: {
      let _cursor_224 = 0;
      const _input_end_226 = rest.end - rest.start | 0;
      let _accept_state_227 = -1;
      let _match_end_228 = -1;
      let _labelled_block_result;
      _L$2: {
        if ((_cursor_224 + 1 | 0) < _input_end_226) {
          if (rest.str.charCodeAt(rest.start + _cursor_224 | 0) === 48) {
            _cursor_224 = _cursor_224 + 1 | 0;
            let _labelled_block_result$2;
            _L$3: {
              let _labelled_block_result$3;
              _L$4: {
                let _labelled_block_result$4;
                _L$5: {
                  const _next_char_230 = rest.str.charCodeAt(rest.start + _cursor_224 | 0);
                  _cursor_224 = _cursor_224 + 1 | 0;
                  if (_next_char_230 < 89) {
                    if (_next_char_230 < 79) {
                      if (_next_char_230 === 66) {
                        _labelled_block_result$2 = undefined;
                        break _L$3;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    } else {
                      if (_next_char_230 > 79) {
                        if (_next_char_230 < 88) {
                          _labelled_block_result = undefined;
                          break _L$2;
                        } else {
                          _labelled_block_result$4 = undefined;
                          break _L$5;
                        }
                      } else {
                        _labelled_block_result$3 = undefined;
                        break _L$4;
                      }
                    }
                  } else {
                    if (_next_char_230 > 97) {
                      if (_next_char_230 < 112) {
                        if (_next_char_230 < 99) {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        } else {
                          if (_next_char_230 > 110) {
                            _labelled_block_result$3 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        }
                      } else {
                        if (_next_char_230 > 119) {
                          if (_next_char_230 < 121) {
                            _labelled_block_result$4 = undefined;
                            break _L$5;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                }
                _accept_state_227 = 2;
                _match_end_228 = _cursor_224;
                _labelled_block_result = undefined;
                break _L$2;
              }
              _accept_state_227 = 1;
              _match_end_228 = _cursor_224;
              _labelled_block_result = undefined;
              break _L$2;
            }
            _accept_state_227 = 0;
            _match_end_228 = _cursor_224;
            _labelled_block_result = undefined;
            break _L$2;
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        } else {
          _labelled_block_result = undefined;
          break _L$2;
        }
      }
      const _bind = _accept_state_227;
      switch (_bind) {
        case 2: {
          const rest$3 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_228, _input_end_226);
          rest$2 = rest$3;
          allow_underscore = true;
          hex = true;
          break _L;
        }
        case 1: {
          const rest$4 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_228, _input_end_226);
          rest$2 = rest$4;
          allow_underscore = true;
          hex = false;
          break _L;
        }
        case 0: {
          const rest$5 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_228, _input_end_226);
          rest$2 = rest$5;
          allow_underscore = true;
          hex = false;
          break _L;
        }
        default: {
          rest$2 = rest;
          allow_underscore = false;
          hex = false;
          break _L;
        }
      }
    }
    let _tmp = rest$2.str;
    let _tmp$2 = rest$2.start;
    let _tmp$3 = rest$2.end;
    let _tmp$4 = allow_underscore;
    let _tmp$5 = false;
    while (true) {
      const rest_str = _tmp;
      const rest_start = _tmp$2;
      const rest_end = _tmp$3;
      const allow_underscore$2 = _tmp$4;
      const follow_underscore = _tmp$5;
      let rest$3;
      _L$2: {
        _L$3: {
          let rest$4;
          _L$4: {
            _L$5: {
              let rest$5;
              _L$6: {
                let rest$6;
                _L$7: {
                  if ((rest_end - rest_start | 0) === 0) {
                    return true;
                  } else {
                    if ((rest_end - rest_start | 0) === 1) {
                      const _x = rest_str.charCodeAt(rest_start);
                      if (_x === 95) {
                        return false;
                      } else {
                        if (_x >= 48 && _x <= 57) {
                          const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                          rest$6 = _x$2;
                          break _L$7;
                        } else {
                          if (_x >= 97 && _x <= 102) {
                            const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                            if (hex) {
                              rest$5 = _x$2;
                              break _L$6;
                            } else {
                              if (_x === 101) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (follow_underscore === true) {
                                  break _L$3;
                                } else {
                                  rest$3 = _x$2;
                                  break _L$2;
                                }
                              }
                            }
                          } else {
                            if (_x >= 65 && _x <= 70) {
                              const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                              if (hex) {
                                rest$5 = _x$2;
                                break _L$6;
                              } else {
                                if (_x === 69) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (follow_underscore === true) {
                                    break _L$3;
                                  } else {
                                    rest$3 = _x$2;
                                    break _L$2;
                                  }
                                }
                              }
                            } else {
                              if (_x === 46) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (_x === 43) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (_x === 45) {
                                    if (follow_underscore === true) {
                                      break _L$5;
                                    } else {
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                      rest$4 = _x$2;
                                      break _L$4;
                                    }
                                  } else {
                                    if (follow_underscore === true) {
                                      break _L$3;
                                    } else {
                                      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(rest_str, 1, rest_start, rest_end);
                                      let _tmp$6;
                                      if (_bind === undefined) {
                                        _tmp$6 = rest_end;
                                      } else {
                                        const _Some = _bind;
                                        _tmp$6 = _Some;
                                      }
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, _tmp$6, rest_end);
                                      rest$3 = _x$2;
                                      break _L$2;
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    } else {
                      const _x = rest_str.charCodeAt(rest_start);
                      if (_x === 95) {
                        if (allow_underscore$2 === false) {
                          return false;
                        } else {
                          const _bind = rest_start + 1 | 0;
                          _tmp$2 = _bind;
                          _tmp$4 = false;
                          _tmp$5 = true;
                          continue;
                        }
                      } else {
                        if (_x >= 48 && _x <= 57) {
                          const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                          rest$6 = _x$2;
                          break _L$7;
                        } else {
                          if (_x >= 97 && _x <= 102) {
                            const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                            if (hex) {
                              rest$5 = _x$2;
                              break _L$6;
                            } else {
                              if (_x === 101) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (follow_underscore === true) {
                                  break _L$3;
                                } else {
                                  rest$3 = _x$2;
                                  break _L$2;
                                }
                              }
                            }
                          } else {
                            if (_x >= 65 && _x <= 70) {
                              const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                              if (hex) {
                                rest$5 = _x$2;
                                break _L$6;
                              } else {
                                if (_x === 69) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (follow_underscore === true) {
                                    break _L$3;
                                  } else {
                                    rest$3 = _x$2;
                                    break _L$2;
                                  }
                                }
                              }
                            } else {
                              if (_x === 46) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (_x === 43) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (_x === 45) {
                                    if (follow_underscore === true) {
                                      break _L$5;
                                    } else {
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                      rest$4 = _x$2;
                                      break _L$4;
                                    }
                                  } else {
                                    if (follow_underscore === true) {
                                      break _L$3;
                                    } else {
                                      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(rest_str, 1, rest_start, rest_end);
                                      let _tmp$6;
                                      if (_bind === undefined) {
                                        _tmp$6 = rest_end;
                                      } else {
                                        const _Some = _bind;
                                        _tmp$6 = _Some;
                                      }
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, _tmp$6, rest_end);
                                      rest$3 = _x$2;
                                      break _L$2;
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
                _tmp = rest$6.str;
                _tmp$2 = rest$6.start;
                _tmp$3 = rest$6.end;
                _tmp$4 = true;
                _tmp$5 = false;
                continue;
              }
              _tmp = rest$5.str;
              _tmp$2 = rest$5.start;
              _tmp$3 = rest$5.end;
              _tmp$4 = true;
              _tmp$5 = false;
              continue;
            }
            return false;
          }
          _tmp = rest$4.str;
          _tmp$2 = rest$4.start;
          _tmp$3 = rest$4.end;
          _tmp$4 = false;
          _tmp$5 = false;
          continue;
        }
        return false;
      }
      _tmp = rest$3.str;
      _tmp$2 = rest$3.start;
      _tmp$3 = rest$3.end;
      _tmp$4 = false;
      _tmp$5 = false;
      continue;
    }
  } else {
    return true;
  }
}
function _M0FPC28internal7strconv14eisel__umul128(a, b) {
  const a_lo = BigInt.asUintN(64, a & 4294967295n);
  const a_hi = BigInt.asUintN(64, BigInt.asUintN(64, a) >> BigInt(32 & 63));
  const b_lo = BigInt.asUintN(64, b & 4294967295n);
  const b_hi = BigInt.asUintN(64, BigInt.asUintN(64, b) >> BigInt(32 & 63));
  const x = BigInt.asUintN(64, a_lo * b_lo);
  const y = BigInt.asUintN(64, BigInt.asUintN(64, a_hi * b_lo) + BigInt.asUintN(64, BigInt.asUintN(64, x) >> BigInt(32 & 63)));
  const z = BigInt.asUintN(64, BigInt.asUintN(64, a_lo * b_hi) + BigInt.asUintN(64, y & 4294967295n));
  const hi = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, a_hi * b_hi) + BigInt.asUintN(64, BigInt.asUintN(64, y) >> BigInt(32 & 63))) + BigInt.asUintN(64, BigInt.asUintN(64, z) >> BigInt(32 & 63)));
  return new _M0TPC28internal7strconv12EiselProduct(BigInt.asUintN(64, a * b), hi);
}
function _M0FPC28internal7strconv20eisel__mul__log2__10(exponent) {
  return (Math.imul(exponent, 108853) | 0) >> 15;
}
function _M0FPC28internal7strconv20try__eisel__lemire64(mantissa, exponent, negative) {
  if (BigInt.asUintN(64, mantissa) === BigInt.asUintN(64, 0n)) {
    return negative ? $i64_reinterpret_f64(9223372036854775808n) : 0;
  }
  if (BigInt.asIntN(64, exponent) < BigInt.asIntN(64, 18446744073709551268n) || BigInt.asIntN(64, exponent) > BigInt.asIntN(64, 347n)) {
    return _M0FPC16double14not__a__number;
  }
  const exponent$2 = Number(BigInt.asIntN(32, exponent)) | 0;
  const table_index = Math.imul(exponent$2 - -348 | 0, 2) | 0;
  const pow_hi = _M0MPC15array13ReadOnlyArray2atGUisEE(_M0FPC28internal7strconv27eisel__lemire__pow10__table, table_index);
  const pow_lo = _M0MPC15array13ReadOnlyArray2atGUisEE(_M0FPC28internal7strconv27eisel__lemire__pow10__table, table_index + 1 | 0);
  const pow_exp2 = 1 + _M0FPC28internal7strconv20eisel__mul__log2__10(exponent$2) | 0;
  const leading_zeros = $i64_clz(mantissa);
  const normalized = BigInt.asUintN(64, mantissa << BigInt(leading_zeros & 63));
  let result_exp2 = ((pow_exp2 + 63 | 0) + 1023 | 0) - leading_zeros | 0;
  const product = _M0FPC28internal7strconv14eisel__umul128(normalized, pow_hi);
  let product_hi = product.hi;
  let product_lo = product.lo;
  if (BigInt.asUintN(64, BigInt.asUintN(64, product_hi & 511n)) === BigInt.asUintN(64, 511n) && BigInt.asUintN(64, BigInt.asUintN(64, product_lo + normalized)) < BigInt.asUintN(64, normalized)) {
    const wider = _M0FPC28internal7strconv14eisel__umul128(normalized, pow_lo);
    let merged_hi = product_hi;
    const merged_lo = BigInt.asUintN(64, product_lo + wider.hi);
    if (BigInt.asUintN(64, merged_lo) < BigInt.asUintN(64, product_lo)) {
      merged_hi = BigInt.asUintN(64, merged_hi + 1n);
    }
    if (BigInt.asUintN(64, BigInt.asUintN(64, merged_hi & 511n)) === BigInt.asUintN(64, 511n) && (BigInt.asUintN(64, BigInt.asUintN(64, merged_lo + 1n)) === BigInt.asUintN(64, 0n) && BigInt.asUintN(64, BigInt.asUintN(64, wider.lo + normalized)) < BigInt.asUintN(64, normalized))) {
      return _M0FPC16double14not__a__number;
    }
    product_hi = merged_hi;
    product_lo = merged_lo;
  }
  const top_bit = Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, product_hi) >> BigInt(63 & 63)))) | 0;
  let result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, product_hi) >> BigInt((top_bit + 9 | 0) & 63));
  result_exp2 = result_exp2 - (1 - top_bit | 0) | 0;
  if (BigInt.asUintN(64, product_lo) === BigInt.asUintN(64, 0n) && (BigInt.asUintN(64, BigInt.asUintN(64, product_hi & 511n)) === BigInt.asUintN(64, 0n) && BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa & 3n)) === BigInt.asUintN(64, 1n))) {
    return _M0FPC16double14not__a__number;
  }
  result_mantissa = BigInt.asUintN(64, result_mantissa + BigInt.asUintN(64, result_mantissa & 1n));
  result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(1 & 63));
  if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(53 & 63))) > BigInt.asUintN(64, 0n)) {
    result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(1 & 63));
    result_exp2 = result_exp2 + 1 | 0;
  }
  if (result_exp2 <= 0 || result_exp2 >= 2047) {
    return _M0FPC16double14not__a__number;
  }
  const exponent_bits = BigInt.asUintN(64, BigInt.asUintN(64, BigInt(result_exp2 >>> 0)) << BigInt(52 & 63));
  let result_bits = BigInt.asUintN(64, exponent_bits | BigInt.asUintN(64, result_mantissa & 4503599627370495n));
  if (negative) {
    result_bits = BigInt.asUintN(64, result_bits | 9223372036854775808n);
  }
  return $i64_reinterpret_f64(result_bits);
}
function _M0MPC28internal7strconv7Decimal9new__priv() {
  return new _M0TPC28internal7strconv7Decimal($makebytes(800, 0), 0, 0, false, false, 0);
}
function _M0MPC28internal7strconv7Decimal4trim(self) {
  while (true) {
    let _tmp;
    if (self.digits_num > 0) {
      const _tmp$2 = self.digits;
      const _tmp$3 = self.digits_num - 1 | 0;
      _tmp = (_tmp$3 >>> 0 < _tmp$2.length ? _tmp$2[_tmp$3] : $oob()) === 0;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      self.digits_num = self.digits_num - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (self.digits_num === 0) {
    self.decimal_point = 0;
    return;
  } else {
    return;
  }
}
function _M0FPC28internal7strconv26parse__decimal__from__view(str) {
  const d = _M0MPC28internal7strconv7Decimal9new__priv();
  let has_dp = false;
  let has_digits = false;
  let rest;
  _L: {
    _L$2: {
      if ((str.end - str.start | 0) >= 1) {
        const _x = str.str.charCodeAt(str.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            d.negative = true;
            rest = _x$2;
            break;
          }
          case 43: {
            rest = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            break;
          }
          default: {
            break _L$2;
          }
        }
      } else {
        break _L$2;
      }
      break _L;
    }
    rest = str;
  }
  let rest$2;
  let _tmp = rest;
  while (true) {
    const rest$3 = _tmp;
    let rest$4;
    _L$2: {
      _L$3: {
        if ((rest$3.end - rest$3.start | 0) >= 1) {
          const _x = rest$3.str.charCodeAt(rest$3.start);
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
            _tmp = _x$2;
            continue;
          } else {
            if (_x === 46) {
              const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
              if (!has_dp) {
                has_dp = true;
                d.decimal_point = d.digits_num;
                _tmp = _x$2;
                continue;
              } else {
                const _bind = _M0FPC28internal7strconv11syntax__errGuE();
                if (_bind.$tag === 1) {
                  const _ok = _bind;
                  _ok._0;
                } else {
                  return _bind;
                }
              }
            } else {
              if (_x >= 48 && _x <= 57) {
                const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
                has_digits = true;
                if (_x === 48 && d.digits_num === 0) {
                  d.decimal_point = d.decimal_point - 1 | 0;
                  _tmp = _x$2;
                  continue;
                }
                if (d.digits_num < d.digits.length) {
                  const _tmp$2 = d.digits;
                  const _tmp$3 = d.digits_num;
                  if (_tmp$3 >>> 0 < _tmp$2.length) {
                    _tmp$2[_tmp$3] = (_x - 48 | 0) & 255;
                  } else {
                    $oob();
                  }
                  d.digits_num = d.digits_num + 1 | 0;
                } else {
                  if (!has_dp) {
                    d.overflowed = d.overflowed + 1 | 0;
                  }
                  if (_x !== 48) {
                    d.truncated = true;
                  }
                }
                _tmp = _x$2;
                continue;
              } else {
                rest$4 = rest$3;
                break _L$3;
              }
            }
          }
        } else {
          rest$4 = rest$3;
          break _L$3;
        }
        break _L$2;
      }
      rest$2 = rest$4;
      break;
    }
    continue;
  }
  if (has_digits) {
    if (!has_dp) {
      d.decimal_point = d.digits_num;
    }
    let rest$3;
    let rest$4;
    _L$2: {
      _L$3: {
        if ((rest$2.end - rest$2.start | 0) >= 1) {
          const _x = rest$2.str.charCodeAt(rest$2.start);
          switch (_x) {
            case 101: {
              const _x$2 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
              rest$4 = _x$2;
              break _L$3;
            }
            case 69: {
              const _x$3 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
              rest$4 = _x$3;
              break _L$3;
            }
            default: {
              rest$3 = rest$2;
            }
          }
        } else {
          rest$3 = rest$2;
        }
        break _L$2;
      }
      let exp_sign = 1;
      let rest$5;
      if ((rest$4.end - rest$4.start | 0) >= 1) {
        const _x = rest$4.str.charCodeAt(rest$4.start);
        switch (_x) {
          case 43: {
            rest$5 = new _M0TPC16string10StringView(rest$4.str, rest$4.start + 1 | 0, rest$4.end);
            break;
          }
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(rest$4.str, rest$4.start + 1 | 0, rest$4.end);
            exp_sign = -1;
            rest$5 = _x$2;
            break;
          }
          default: {
            rest$5 = rest$4;
          }
        }
      } else {
        rest$5 = rest$4;
      }
      _L$4: {
        _L$5: {
          if ((rest$5.end - rest$5.start | 0) >= 1) {
            const _x = rest$5.str.charCodeAt(rest$5.start);
            if (_x >= 48 && _x <= 57) {
              const effective_dp = d.decimal_point + d.overflowed | 0;
              const exp_limit = exp_sign > 0 ? (effective_dp < 311 ? 311 - effective_dp | 0 : 0) : effective_dp > -331 ? effective_dp + 331 | 0 : 0;
              let exp = 0;
              let rest$6;
              let _tmp$2 = rest$5;
              while (true) {
                const rest$7 = _tmp$2;
                let rest$8;
                _L$6: {
                  if ((rest$7.end - rest$7.start | 0) >= 1) {
                    const _x$2 = rest$7.str.charCodeAt(rest$7.start);
                    if (_x$2 === 95) {
                      const _x$3 = new _M0TPC16string10StringView(rest$7.str, rest$7.start + 1 | 0, rest$7.end);
                      _tmp$2 = _x$3;
                      continue;
                    } else {
                      if (_x$2 >= 48 && _x$2 <= 57) {
                        const _x$3 = new _M0TPC16string10StringView(rest$7.str, rest$7.start + 1 | 0, rest$7.end);
                        if (exp < exp_limit) {
                          exp = (Math.imul(exp, 10) | 0) + (_x$2 - 48 | 0) | 0;
                          if (exp > exp_limit) {
                            exp = exp_limit;
                          }
                        }
                        _tmp$2 = _x$3;
                        continue;
                      } else {
                        rest$8 = rest$7;
                        break _L$6;
                      }
                    }
                  } else {
                    rest$8 = rest$7;
                    break _L$6;
                  }
                }
                rest$6 = rest$8;
                break;
              }
              d.decimal_point = d.decimal_point + (Math.imul(exp_sign, exp) | 0) | 0;
              rest$3 = rest$6;
            } else {
              break _L$5;
            }
          } else {
            break _L$5;
          }
          break _L$4;
        }
        const _bind = _M0FPC28internal7strconv11syntax__errGlE();
        if (_bind.$tag === 1) {
          const _ok = _bind;
          rest$3 = _ok._0;
        } else {
          return _bind;
        }
      }
    }
    if ((rest$3.end - rest$3.start | 0) === 0) {
      _M0MPC28internal7strconv7Decimal4trim(d);
      return new _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok(d);
    } else {
      return _M0FPC28internal7strconv11syntax__errGlE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGlE();
  }
}
function _M0FPC28internal7strconv20parse__decimal__priv(str) {
  return _M0FPC28internal7strconv26parse__decimal__from__view(str);
}
function _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, negative) {
  const biased_exp = exponent - _M0FPC28internal7strconv12double__info.bias | 0;
  let bits = BigInt.asUintN(64, mantissa & BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)) - 1n));
  const exp_bits = BigInt.asUintN(64, BigInt(biased_exp & ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)));
  bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, exp_bits << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)));
  if (negative) {
    bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)) << BigInt(_M0FPC28internal7strconv12double__info.exponent_bits & 63)));
  }
  return bits;
}
function _M0MPC28internal7strconv7Decimal17should__round__up(self, d) {
  if (d < 0 || d >= self.digits_num) {
    return false;
  }
  let _tmp;
  const _tmp$2 = self.digits;
  if ((d >>> 0 < _tmp$2.length ? _tmp$2[d] : $oob()) === 5) {
    _tmp = (d + 1 | 0) === self.digits_num;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    if (self.truncated) {
      return true;
    }
    let _tmp$3;
    if (d > 0) {
      const _tmp$4 = self.digits;
      const _tmp$5 = d - 1 | 0;
      if (2 === 0) {
        $panic();
      }
      _tmp$3 = ((_tmp$5 >>> 0 < _tmp$4.length ? _tmp$4[_tmp$5] : $oob()) % 2 | 0) !== 0;
    } else {
      _tmp$3 = false;
    }
    return _tmp$3;
  }
  const _tmp$3 = self.digits;
  return (d >>> 0 < _tmp$3.length ? _tmp$3[d] : $oob()) >= 5;
}
function _M0MPC28internal7strconv7Decimal16rounded__integer(self) {
  if (self.decimal_point > 20) {
    return 18446744073709551615n;
  }
  let _tmp = 0n;
  let _tmp$2 = 0;
  while (true) {
    const n = _tmp;
    const i = _tmp$2;
    if (i < self.decimal_point && i < self.digits_num) {
      const _tmp$3 = BigInt.asUintN(64, n * 10n);
      const _tmp$4 = self.digits;
      _tmp = BigInt.asUintN(64, _tmp$3 + _M0MPC14byte4Byte9to__int64(i >>> 0 < _tmp$4.length ? _tmp$4[i] : $oob()));
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      let n$2;
      let _tmp$3 = n;
      let _tmp$4 = i;
      while (true) {
        const n$3 = _tmp$3;
        const i$2 = _tmp$4;
        if (i$2 < self.decimal_point) {
          _tmp$3 = BigInt.asUintN(64, n$3 * 10n);
          _tmp$4 = i$2 + 1 | 0;
          continue;
        } else {
          n$2 = n$3;
          break;
        }
      }
      return _M0MPC28internal7strconv7Decimal17should__round__up(self, self.decimal_point) ? BigInt.asUintN(64, n$2 + 1n) : n$2;
    }
  }
}
function _M0MPC28internal7strconv7Decimal11new__digits(self, s) {
  const new_digits = _M0MPC15array13ReadOnlyArray2atGUisEE(_M0FPC28internal7strconv19left__shift__cheats, s)._0;
  const cheat_num = _M0MPC15array13ReadOnlyArray2atGUisEE(_M0FPC28internal7strconv19left__shift__cheats, s)._1;
  const _bind = cheat_num.length;
  let less;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      const code_unit = cheat_num.charCodeAt(i);
      if (i >= self.digits_num) {
        less = true;
        break;
      }
      const d = code_unit - 48 | 0;
      const _tmp$2 = self.digits;
      if ((i >>> 0 < _tmp$2.length ? _tmp$2[i] : $oob()) !== d) {
        const _tmp$3 = self.digits;
        less = (i >>> 0 < _tmp$3.length ? _tmp$3[i] : $oob()) < d;
        break;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      less = false;
      break;
    }
  }
  return less ? new_digits - 1 | 0 : new_digits;
}
function _M0MPC28internal7strconv7Decimal11left__shift(self, s) {
  const new_digits = _M0MPC28internal7strconv7Decimal11new__digits(self, s);
  let read_index = self.digits_num - 1 | 0;
  let write_index = self.digits_num + new_digits | 0;
  let acc = 0n;
  while (true) {
    if (read_index >= 0) {
      const _tmp = self.digits;
      const _tmp$2 = read_index;
      const d = _M0MPC14byte4Byte9to__int64(_tmp$2 >>> 0 < _tmp.length ? _tmp[_tmp$2] : $oob());
      acc = BigInt.asUintN(64, acc + BigInt.asUintN(64, d << BigInt(s & 63)));
      if (10n === 0n) {
        $panic();
      }
      const quo = BigInt.asUintN(64, BigInt.asIntN(64, acc) / BigInt.asIntN(64, 10n));
      const rem = Number(BigInt.asIntN(32, BigInt.asUintN(64, acc - BigInt.asUintN(64, quo * 10n)))) | 0;
      write_index = write_index - 1 | 0;
      if (write_index < self.digits.length) {
        const _tmp$3 = self.digits;
        const _tmp$4 = write_index;
        if (_tmp$4 >>> 0 < _tmp$3.length) {
          _tmp$3[_tmp$4] = rem & 255;
        } else {
          $oob();
        }
      } else {
        if (rem !== 0) {
          self.truncated = true;
        }
      }
      acc = quo;
      read_index = read_index - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (BigInt.asIntN(64, acc) > BigInt.asIntN(64, 0n)) {
      if (10n === 0n) {
        $panic();
      }
      const quo = BigInt.asUintN(64, BigInt.asIntN(64, acc) / BigInt.asIntN(64, 10n));
      const rem = Number(BigInt.asIntN(32, BigInt.asUintN(64, acc - BigInt.asUintN(64, 10n * quo)))) | 0;
      write_index = write_index - 1 | 0;
      if (write_index < self.digits.length) {
        const _tmp = self.digits;
        const _tmp$2 = write_index;
        if (_tmp$2 >>> 0 < _tmp.length) {
          _tmp[_tmp$2] = rem & 255;
        } else {
          $oob();
        }
      } else {
        if (rem !== 0) {
          self.truncated = true;
        }
      }
      acc = quo;
      continue;
    } else {
      break;
    }
  }
  self.digits_num = self.digits_num + new_digits | 0;
  if (self.digits_num > self.digits.length) {
    self.digits_num = self.digits.length;
  }
  self.decimal_point = self.decimal_point + new_digits | 0;
  _M0MPC28internal7strconv7Decimal4trim(self);
}
function _M0MPC28internal7strconv7Decimal12right__shift(self, s) {
  let read_index = 0;
  let write_index = 0;
  let acc = 0n;
  while (true) {
    if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63))) === BigInt.asUintN(64, 0n)) {
      if (read_index >= self.digits_num) {
        while (true) {
          if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63))) === BigInt.asUintN(64, 0n)) {
            acc = BigInt.asUintN(64, acc * 10n);
            read_index = read_index + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        break;
      }
      const _tmp = self.digits;
      const _tmp$2 = read_index;
      const d = _tmp$2 >>> 0 < _tmp.length ? _tmp[_tmp$2] : $oob();
      acc = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + _M0MPC14byte4Byte9to__int64(d));
      read_index = read_index + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  self.decimal_point = self.decimal_point - (read_index - 1 | 0) | 0;
  const mask = BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(s & 63)) - 1n);
  while (true) {
    if (read_index < self.digits_num) {
      const out = BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63));
      const _tmp = self.digits;
      const _tmp$2 = write_index;
      if (_tmp$2 >>> 0 < _tmp.length) {
        _tmp[_tmp$2] = _M0MPC16uint646UInt648to__byte(out);
      } else {
        $oob();
      }
      write_index = write_index + 1 | 0;
      acc = BigInt.asUintN(64, acc & mask);
      const _tmp$3 = self.digits;
      const _tmp$4 = read_index;
      const d = _tmp$4 >>> 0 < _tmp$3.length ? _tmp$3[_tmp$4] : $oob();
      acc = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + _M0MPC14byte4Byte9to__int64(d));
      read_index = read_index + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (BigInt.asUintN(64, acc) > BigInt.asUintN(64, 0n)) {
      const out = BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63));
      if (write_index < self.digits.length) {
        const _tmp = self.digits;
        const _tmp$2 = write_index;
        if (_tmp$2 >>> 0 < _tmp.length) {
          _tmp[_tmp$2] = _M0MPC16uint646UInt648to__byte(out);
        } else {
          $oob();
        }
        write_index = write_index + 1 | 0;
      } else {
        if (BigInt.asUintN(64, out) > BigInt.asUintN(64, 0n)) {
          self.truncated = true;
        }
      }
      acc = BigInt.asUintN(64, acc & mask);
      acc = BigInt.asUintN(64, acc * 10n);
      continue;
    } else {
      break;
    }
  }
  self.digits_num = write_index;
  _M0MPC28internal7strconv7Decimal4trim(self);
}
function _M0MPC28internal7strconv7Decimal11shift__priv(self, s) {
  if (self.digits_num === 0) {
    return undefined;
  }
  let s$2 = s;
  if (s$2 > 0) {
    while (true) {
      if (s$2 > 59) {
        _M0MPC28internal7strconv7Decimal11left__shift(self, 59);
        s$2 = s$2 - 59 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC28internal7strconv7Decimal11left__shift(self, s$2);
  }
  if (s$2 < 0) {
    while (true) {
      if (s$2 < -59) {
        _M0MPC28internal7strconv7Decimal12right__shift(self, 59);
        s$2 = s$2 + 59 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC28internal7strconv7Decimal12right__shift(self, -s$2 | 0);
    return;
  } else {
    return;
  }
}
function _M0MPC28internal7strconv7Decimal16to__double__priv(self) {
  let exponent = 0;
  let mantissa = 0n;
  const effective_dp = self.decimal_point + self.overflowed | 0;
  if (self.digits_num === 0 || effective_dp < -330) {
    mantissa = 0n;
    exponent = _M0FPC28internal7strconv12double__info.bias;
    const bits = _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, self.negative);
    return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok($i64_reinterpret_f64(bits));
  }
  if (self.decimal_point > 310) {
    const _bind = _M0FPC28internal7strconv10range__errGuE();
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  self.decimal_point = self.decimal_point + self.overflowed | 0;
  while (true) {
    if (self.decimal_point > 0) {
      const n = self.decimal_point >= _M0MPC15array13ReadOnlyArray6lengthGiE(_M0FPC28internal7strconv6powtab) ? 60 : _M0MPC15array13ReadOnlyArray2atGiE(_M0FPC28internal7strconv6powtab, self.decimal_point);
      _M0MPC28internal7strconv7Decimal11shift__priv(self, -n | 0);
      exponent = exponent + n | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    let _tmp;
    if (self.decimal_point < 0) {
      _tmp = true;
    } else {
      let _tmp$2;
      if (self.decimal_point === 0) {
        const _tmp$3 = self.digits;
        _tmp$2 = (0 >>> 0 < _tmp$3.length ? _tmp$3[0] : $oob()) < 5;
      } else {
        _tmp$2 = false;
      }
      _tmp = _tmp$2;
    }
    if (_tmp) {
      const n = (-self.decimal_point | 0) >= _M0MPC15array13ReadOnlyArray6lengthGiE(_M0FPC28internal7strconv6powtab) ? 60 : _M0MPC15array13ReadOnlyArray2atGiE(_M0FPC28internal7strconv6powtab, -self.decimal_point | 0);
      _M0MPC28internal7strconv7Decimal11shift__priv(self, n);
      exponent = exponent - n | 0;
      continue;
    } else {
      break;
    }
  }
  exponent = exponent - 1 | 0;
  if (exponent < (_M0FPC28internal7strconv12double__info.bias + 1 | 0)) {
    const n = (_M0FPC28internal7strconv12double__info.bias + 1 | 0) - exponent | 0;
    _M0MPC28internal7strconv7Decimal11shift__priv(self, -n | 0);
    exponent = exponent + n | 0;
  }
  if ((exponent - _M0FPC28internal7strconv12double__info.bias | 0) >= ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)) {
    const _bind = _M0FPC28internal7strconv10range__errGuE();
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  _M0MPC28internal7strconv7Decimal11shift__priv(self, _M0FPC28internal7strconv12double__info.mantissa_bits + 1 | 0);
  mantissa = _M0MPC28internal7strconv7Decimal16rounded__integer(self);
  if (BigInt.asUintN(64, mantissa) === BigInt.asUintN(64, BigInt.asUintN(64, 2n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)))) {
    mantissa = BigInt.asUintN(64, BigInt.asIntN(64, mantissa) >> BigInt(1 & 63));
    exponent = exponent + 1 | 0;
    if ((exponent - _M0FPC28internal7strconv12double__info.bias | 0) >= ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)) {
      const _bind = _M0FPC28internal7strconv10range__errGuE();
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
  }
  if (BigInt.asUintN(64, BigInt.asUintN(64, mantissa & BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)))) === BigInt.asUintN(64, 0n)) {
    exponent = _M0FPC28internal7strconv12double__info.bias;
  }
  const bits = _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, self.negative);
  return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok($i64_reinterpret_f64(bits));
}
function _M0FPC28internal7strconv17pow10__fast__path(exponent) {
  return _M0MPC15array13ReadOnlyArray2atGdE(_M0FPC28internal7strconv5table, exponent & 31);
}
function _M0MPC28internal7strconv6Number14is__fast__path(self) {
  return BigInt.asIntN(64, _M0FPC28internal7strconv25min__exponent__fast__path) <= BigInt.asIntN(64, self.exponent) && (BigInt.asIntN(64, self.exponent) <= BigInt.asIntN(64, _M0FPC28internal7strconv36max__exponent__disguised__fast__path) && (BigInt.asUintN(64, self.mantissa) <= BigInt.asUintN(64, _M0FPC28internal7strconv25max__mantissa__fast__path) && !self.many_digits));
}
function _M0MPC28internal7strconv6Number15try__fast__path(self) {
  if (_M0MPC28internal7strconv6Number14is__fast__path(self)) {
    let value;
    if (BigInt.asIntN(64, self.exponent) <= BigInt.asIntN(64, _M0FPC28internal7strconv25max__exponent__fast__path)) {
      const value$2 = $f64_convert_i64_u(BigInt.asUintN(64, self.mantissa));
      value = BigInt.asIntN(64, self.exponent) < BigInt.asIntN(64, 0n) ? value$2 / _M0FPC28internal7strconv17pow10__fast__path(-(Number(BigInt.asIntN(32, self.exponent)) | 0) | 0) : value$2 * _M0FPC28internal7strconv17pow10__fast__path(Number(BigInt.asIntN(32, self.exponent)) | 0);
    } else {
      const shift = BigInt.asUintN(64, self.exponent - _M0FPC28internal7strconv25max__exponent__fast__path);
      const _bind = _M0FPC28internal7strconv12checked__mul(self.mantissa, _M0MPC15array13ReadOnlyArray2atGUisEE(_M0FPC28internal7strconv10int__pow10, Number(BigInt.asIntN(32, shift)) | 0));
      if (_bind === undefined) {
        return _M0DTPC16option6OptionGdE4None__;
      } else {
        const _Some = _bind;
        const _mantissa = _Some;
        if (BigInt.asUintN(64, _mantissa) > BigInt.asUintN(64, _M0FPC28internal7strconv25max__mantissa__fast__path)) {
          return _M0DTPC16option6OptionGdE4None__;
        }
        value = $f64_convert_i64_u(BigInt.asUintN(64, _mantissa)) * _M0FPC28internal7strconv17pow10__fast__path(Number(BigInt.asIntN(32, _M0FPC28internal7strconv25max__exponent__fast__path)) | 0);
      }
    }
    return new _M0DTPC16option6OptionGdE4Some(self.negative ? -value : value);
  } else {
    return _M0DTPC16option6OptionGdE4None__;
  }
}
function _M0FPC28internal7strconv13parse__double(str) {
  if (!_M0MPC16string10StringView9is__empty(str)) {
    if (_M0FPC28internal7strconv17check__underscore(str)) {
      const _bind = _M0FPC28internal7strconv13parse__number(str);
      let _bind$2;
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _bind$2 = _ok._0;
      } else {
        return _bind;
      }
      if (_bind$2 === undefined) {
        return _M0FPC28internal7strconv15parse__inf__nan(str);
      } else {
        const _Some = _bind$2;
        const _num = _Some;
        const _bind$3 = _M0MPC28internal7strconv6Number15try__fast__path(_num);
        if (_bind$3.$tag === 1) {
          const _Some$2 = _bind$3;
          const _value = _Some$2._0;
          return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_value);
        } else {
          const fast = _num.many_digits ? _M0FPC16double14not__a__number : _M0FPC28internal7strconv20try__eisel__lemire64(_num.mantissa, _num.exponent, _num.negative);
          if (_M0MPC16double6Double7is__nan(fast)) {
            const _bind$4 = _M0FPC28internal7strconv20parse__decimal__priv(str);
            let _tmp;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _tmp = _ok._0;
            } else {
              return _bind$4;
            }
            return _M0MPC28internal7strconv7Decimal16to__double__priv(_tmp);
          } else {
            return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(fast);
          }
        }
      }
    } else {
      return _M0FPC28internal7strconv11syntax__errGdE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGdE();
  }
}
function _M0MPC14json4Json6object(object) {
  return new _M0DTPC14json4Json6Object(object);
}
function _M0MPC14json4Json6number(number, repr) {
  return new _M0DTPC14json4Json6Number(number, repr);
}
function _M0MPC14json4Json6string(string) {
  return new _M0DTPC14json4Json6String(string);
}
function _M0MPC14json4Json7boolean(boolean) {
  return boolean ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__;
}
function _M0MPC14json4Json4JsonGdE(value) {
  return _M0IPC16double6DoublePC14json6ToJson8to__json(value);
}
function _M0IPC14bool4BoolPC14json6ToJson8to__json(self) {
  return self ? _M0MPC14json4Json7boolean(true) : _M0MPC14json4Json7boolean(false);
}
function _M0IPC16double6DoublePC14json6ToJson8to__json(self) {
  return self !== self ? _M0MPC14json4Json6string("NaN") : self > $i64_reinterpret_f64(9218868437227405311n) ? _M0MPC14json4Json6string("Infinity") : self < $i64_reinterpret_f64(18442240474082181119n) ? _M0MPC14json4Json6string("-Infinity") : _M0MPC14json4Json6number(self, undefined);
}
function _M0IPC16string6StringPC14json6ToJson8to__json(self) {
  return new _M0DTPC14json4Json6String(self);
}
function _M0FPC14json19needs__escape__unit(code, escape_slash) {
  return code === 34 || (code === 92 || (code < 32 || escape_slash && code === 47));
}
function _M0FPC14json21first__escape__scalar(str, escape_slash, start, end) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (_M0FPC14json19needs__escape__unit(str.charCodeAt(i), escape_slash)) {
        return i;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return end;
}
function _M0FPC14json13first__escape(str, escape_slash) {
  return _M0FPC14json21first__escape__scalar(str, escape_slash, 0, str.length);
}
function _M0FPC14json13write__escape(buf, code) {
  switch (code) {
    case 34: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\\"");
      return;
    }
    case 92: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\\\");
      return;
    }
    case 47: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\/");
      return;
    }
    case 10: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\n");
      return;
    }
    case 13: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\r");
      return;
    }
    case 8: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\b");
      return;
    }
    case 9: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\t");
      return;
    }
    case 12: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\f");
      return;
    }
    default: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\u00");
      _M0MPB13StringBuilder13write__objectGsE(buf, _M0MPC14byte4Byte7to__hex(code & 255));
      return;
    }
  }
}
function _M0FPC14json14write__escaped(buf, str, escape_slash) {
  const first = _M0FPC14json13first__escape(str, escape_slash);
  if (first === str.length) {
    _M0IPB13StringBuilderPB6Logger13write__string(buf, str);
    return undefined;
  }
  let run_start = 0;
  const _bind = str.length;
  let _tmp = first;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      const code = str.charCodeAt(i);
      if (_M0FPC14json19needs__escape__unit(code, escape_slash)) {
        _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, i));
        _M0FPC14json13write__escape(buf, code);
        run_start = i + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, undefined));
}
function _M0FPC14json13write__indent(buf, cache, level, indent) {
  while (true) {
    if (cache.len <= level) {
      if (cache.len >= 1) {
        const _bind = cache.len - 1 | 0;
        const _last = cache.buf[_bind];
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(cache, `${_last}${_M0MPC16string6String6repeat(" ", indent)}`);
      } else {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(cache, "\n");
      }
      continue;
    } else {
      break;
    }
  }
  if (level < 0 || level >= cache.len) {
    $panic();
  }
  _M0IPB13StringBuilderPB6Logger13write__string(buf, cache.buf[level]);
}
function _M0MPC14json4Json17stringify_2einner(self, escape_slash, indent, replacer) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(0);
  const indent_cache = new _M0TPB5ArrayGsE([], 0);
  const stack = new _M0TPB5ArrayGRPC14json10WriteFrameE([], 0);
  let depth = 0;
  let _tmp = self;
  _L: while (true) {
    const x = _tmp;
    if (x === undefined) {
      if (stack.len === 0) {
        break;
      } else {
        const _bind = stack.len - 1 | 0;
        const _x = stack.buf[_bind];
        if (_x.$tag === 0) {
          const _Array = _x;
          const _arr = _Array._0;
          const _i = _Array._1;
          if (_i < _arr.len) {
            if (_i < 0 || _i >= _arr.len) {
              $panic();
            }
            const element = _arr.buf[_i];
            _Array._1 = _i + 1 | 0;
            if (_i > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
              if (indent > 0) {
                _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
              }
            }
            _tmp = element;
            continue;
          } else {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 93);
            _tmp = undefined;
            continue;
          }
        } else {
          const _Object = _x;
          const _iterator = _Object._0;
          const _first = _Object._1;
          const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_iterator);
          if (_bind$2 === undefined) {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0 && !_first) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 125);
            _tmp = undefined;
            continue;
          } else {
            const _Some = _bind$2;
            const _x$2 = _Some;
            const _k = _x$2._0;
            const _v = _x$2._1;
            let v2 = _v;
            if (replacer === undefined) {
            } else {
              const _Some$2 = replacer;
              const _replacer = _Some$2;
              const _func = _replacer.f;
              const _bind$3 = _func(_k, _v);
              if (_bind$3 === undefined) {
                _tmp = undefined;
                continue;
              } else {
                const _Some$3 = _bind$3;
                const _v$2 = _Some$3;
                v2 = _v$2;
              }
            }
            if (!_first) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
            }
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
            _M0FPC14json14write__escaped(buf, _k, escape_slash);
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "\":");
            if (indent > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 32);
            }
            _Object._1 = false;
            _tmp = v2;
            continue;
          }
        }
      }
    } else {
      const _Some = x;
      const _value = _Some;
      switch (_value.$tag) {
        case 6: {
          const _Object = _value;
          const _members = _Object._0;
          if (_M0MPB3Map9is__emptyGsRPC14json4JsonE(_members)) {
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "{}");
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 123);
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(stack, new _M0DTPC14json10WriteFrame6Object(_M0MPB3Map4iterGsRPC14json4JsonE(_members), true));
          }
          break;
        }
        case 5: {
          const _Array = _value;
          const _arr = _Array._0;
          if (_M0MPC15array5Array9is__emptyGRPC14json4JsonE(_arr)) {
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "[]");
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 91);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(stack, new _M0DTPC14json10WriteFrame5Array(_arr, 0));
          }
          break;
        }
        case 4: {
          const _String = _value;
          const _s = _String._0;
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          _M0FPC14json14write__escaped(buf, _s, escape_slash);
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          break;
        }
        case 3: {
          const _Number = _value;
          const _n = _Number._0;
          const _repr = _Number._1;
          if (_repr === undefined) {
            if (!_M0MPC16double6Double10is__finite(_n)) {
              _tmp = _M0MPC14json4Json4JsonGdE(_n);
              continue _L;
            } else {
              _M0MPB13StringBuilder13write__objectGdE(buf, _n);
            }
          } else {
            const _Some$2 = _repr;
            const _r = _Some$2;
            _M0IPB13StringBuilderPB6Logger13write__string(buf, _r);
          }
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "true");
          break;
        }
        case 2: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "false");
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "null");
        }
      }
      _tmp = undefined;
      continue;
    }
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0MPC13ref3Ref3RefGsE(x) {
  return new _M0TPC13ref3RefGsE(x);
}
function _M0MPC13ref3Ref3RefGuE(x) {
  return new _M0TPC13ref3RefGuE(x);
}
function _M0MPC15bench5Bench5Bench() {
  const buffer = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const summaries = new _M0TPB5ArrayGRPC15bench7SummaryE([], 0);
  return new _M0TPC15bench5Bench(buffer, summaries, { self: _M0MPC13ref3Ref3RefGuE(undefined), method_table: _M0FP091moonbitlang_2fcore_2fref_2fRef_5bUnit_5d_24as_24_40moonbitlang_2fcore_2fbench_2eOpaqueValue });
}
function _M0MPC15bench5Bench4keepGsE(self, value) {
  const trait_object = { self: _M0MPC13ref3Ref3RefGsE(value), method_table: _M0FP093moonbitlang_2fcore_2fref_2fRef_5bString_5d_24as_24_40moonbitlang_2fcore_2fbench_2eOpaqueValue };
  self._storage = trait_object;
}
function _M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(_x_2631, _x_2632) {
  if (_x_2631 === 0) {
    if (_x_2632 === 0) {
      return true;
    } else {
      return false;
    }
  } else {
    if (_x_2632 === 1) {
      return true;
    } else {
      return false;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark13int__to__char(n) {
  const _bind = _M0MPC13int3Int8to__char(n);
  if (_bind === -1) {
    return 65533;
  } else {
    const _Some = _bind;
    const _c = _Some;
    return _c;
  }
}
function _M0FP212yuxuan_2dfan8moonmark15is__blank__char(c) {
  return c === 32 || c === 9;
}
function _M0FP212yuxuan_2dfan8moonmark9is__digit(c) {
  return c >= 48 && c <= 57;
}
function _M0FP212yuxuan_2dfan8moonmark9is__alpha(c) {
  return c >= 97 && c <= 122 || c >= 65 && c <= 90;
}
function _M0FP212yuxuan_2dfan8moonmark9is__alnum(c) {
  return _M0FP212yuxuan_2dfan8moonmark9is__alpha(c) || _M0FP212yuxuan_2dfan8moonmark9is__digit(c);
}
function _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(c) {
  return _M0MPC14char4Char22is__ascii__punctuation(c);
}
function _M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(c) {
  if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
    return true;
  } else {
    const _bind = c;
    switch (_bind) {
      case 160: {
        return true;
      }
      case 5760: {
        return true;
      }
      case 8192: {
        return true;
      }
      case 8193: {
        return true;
      }
      case 8194: {
        return true;
      }
      case 8195: {
        return true;
      }
      case 8196: {
        return true;
      }
      case 8197: {
        return true;
      }
      case 8198: {
        return true;
      }
      case 8199: {
        return true;
      }
      case 8200: {
        return true;
      }
      case 8201: {
        return true;
      }
      case 8202: {
        return true;
      }
      case 8232: {
        return true;
      }
      case 8233: {
        return true;
      }
      case 8239: {
        return true;
      }
      case 8287: {
        return true;
      }
      case 12288: {
        return true;
      }
      default: {
        return false;
      }
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line) {
  const n = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (n.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, n.val) === 32) {
      n.val = n.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP212yuxuan_2dfan8moonmark15is__blank__line(line) {
  const _bind = line.len;
  const _bind$2 = line.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c !== 32 && c !== 9) {
        return false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, start, end) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const s = start < 0 ? 0 : start > len ? len : start;
  const e = end < 0 ? 0 : end > len ? len : end;
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(s);
  while (true) {
    if (i.val < e) {
      _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(chars, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark18trim__start__chars(chars) {
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && _M0FP212yuxuan_2dfan8moonmark15is__blank__char(_M0MPC15array5Array2atGcE(chars, i.val))) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, i.val, _M0MPC15array5Array6lengthGcE(chars));
}
function _M0FP212yuxuan_2dfan8moonmark16trim__end__chars(chars) {
  const e = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(chars));
  while (true) {
    if (e.val > 0 && _M0FP212yuxuan_2dfan8moonmark15is__blank__char(_M0MPC15array5Array2atGcE(chars, e.val - 1 | 0))) {
      e.val = e.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, 0, e.val);
}
function _M0FP212yuxuan_2dfan8moonmark11trim__chars(chars) {
  return _M0FP212yuxuan_2dfan8moonmark16trim__end__chars(_M0FP212yuxuan_2dfan8moonmark18trim__start__chars(chars));
}
function _M0FP212yuxuan_2dfan8moonmark12ascii__lower(chars) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c >= 65 && c <= 90) {
        _M0MPC15array5Array4pushGcE(out, _M0FP212yuxuan_2dfan8moonmark13int__to__char(c + 32 | 0));
      } else {
        _M0MPC15array5Array4pushGcE(out, c);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark18unicode__lowercase(c) {
  const cp = c;
  return cp >= 65 && cp <= 90 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp + 32 | 0) : cp >= 192 && (cp <= 222 && cp !== 215) ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp + 32 | 0) : cp >= 913 && (cp <= 939 && cp !== 930) ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp + 32 | 0) : cp >= 1024 && cp <= 1039 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp + 80 | 0) : cp >= 1040 && cp <= 1071 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp + 32 | 0) : c;
}
function _M0FP212yuxuan_2dfan8moonmark18push__case__folded(out, c) {
  const cp = c;
  if (cp === 223 || cp === 7838) {
    _M0MPC15array5Array4pushGcE(out, 115);
    _M0MPC15array5Array4pushGcE(out, 115);
    return;
  } else {
    if (cp === 64256) {
      _M0MPC15array5Array4pushGcE(out, 102);
      _M0MPC15array5Array4pushGcE(out, 102);
      return;
    } else {
      if (cp === 64257) {
        _M0MPC15array5Array4pushGcE(out, 102);
        _M0MPC15array5Array4pushGcE(out, 105);
        return;
      } else {
        if (cp === 64258) {
          _M0MPC15array5Array4pushGcE(out, 102);
          _M0MPC15array5Array4pushGcE(out, 108);
          return;
        } else {
          if (cp === 64259) {
            _M0MPC15array5Array4pushGcE(out, 102);
            _M0MPC15array5Array4pushGcE(out, 102);
            _M0MPC15array5Array4pushGcE(out, 105);
            return;
          } else {
            if (cp === 64260) {
              _M0MPC15array5Array4pushGcE(out, 102);
              _M0MPC15array5Array4pushGcE(out, 102);
              _M0MPC15array5Array4pushGcE(out, 108);
              return;
            } else {
              if (cp === 64261 || cp === 64262) {
                _M0MPC15array5Array4pushGcE(out, 115);
                _M0MPC15array5Array4pushGcE(out, 116);
                return;
              } else {
                _M0MPC15array5Array4pushGcE(out, _M0FP212yuxuan_2dfan8moonmark18unicode__lowercase(c));
                return;
              }
            }
          }
        }
      }
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark16normalize__label(chars) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  const len = _M0MPC15array5Array6lengthGcE(chars);
  while (true) {
    if (i.val < len && _M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(_M0MPC15array5Array2atGcE(chars, i.val))) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const pending_space = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(c)) {
        pending_space.val = true;
      } else {
        if (pending_space.val && _M0MPC15array5Array6lengthGcE(out) > 0) {
          _M0MPC15array5Array4pushGcE(out, 32);
        }
        pending_space.val = false;
        _M0FP212yuxuan_2dfan8moonmark18push__case__folded(out, c);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(chars, prefix) {
  const p = _M0MPC16string6String9to__array(prefix);
  if (_M0MPC15array5Array6lengthGcE(chars) < _M0MPC15array5Array6lengthGcE(p)) {
    return false;
  }
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(p)) {
      const a = _M0MPC15array5Array2atGcE(chars, i.val);
      const b = _M0MPC15array5Array2atGcE(p, i.val);
      const al = a >= 65 && a <= 90 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(a + 32 | 0) : a;
      const bl = b >= 65 && b <= 90 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(b + 32 | 0) : b;
      if (al !== bl) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars) {
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(chars.buf, 0, chars.len));
}
function _M0FP212yuxuan_2dfan8moonmark11push__chars(dst, src) {
  const _bind = src.len;
  const _bind$2 = src.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      _M0MPC15array5Array4pushGcE(dst, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark21compare__strings__lex(a, b) {
  const ac = _M0MPC16string6String9to__array(a);
  const bc = _M0MPC16string6String9to__array(b);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(ac) && i.val < _M0MPC15array5Array6lengthGcE(bc)) {
      if (_M0MPC15array5Array2atGcE(ac, i.val) !== _M0MPC15array5Array2atGcE(bc, i.val)) {
        return _M0MPC15array5Array2atGcE(ac, i.val) < _M0MPC15array5Array2atGcE(bc, i.val) ? -1 : 1;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC15array5Array6lengthGcE(ac) === _M0MPC15array5Array6lengthGcE(bc) ? 0 : _M0MPC15array5Array6lengthGcE(ac) < _M0MPC15array5Array6lengthGcE(bc) ? -1 : 1;
}
function _M0FP212yuxuan_2dfan8moonmark18sorted__toml__keys(table) {
  const keys = new _M0TPB5ArrayGsE([], 0);
  const _it = _M0MPB3Map4keysGssE(table);
  while (true) {
    let k;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _k = _Some;
        k = _k;
        break _L;
      }
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(keys, k);
    continue;
  }
  _M0MPC15array5Array8sort__byGsE(keys, _M0FP212yuxuan_2dfan8moonmark21compare__strings__lex);
  return keys;
}
function _M0FP212yuxuan_2dfan8moonmark18toml__escape__char(out, c) {
  const n = c;
  if (c === 34) {
    _M0MPC15array5Array4pushGcE(out, 92);
    _M0MPC15array5Array4pushGcE(out, 34);
    return;
  } else {
    if (c === 92) {
      _M0MPC15array5Array4pushGcE(out, 92);
      _M0MPC15array5Array4pushGcE(out, 92);
      return;
    } else {
      if (n === 8) {
        _M0MPC15array5Array4pushGcE(out, 92);
        _M0MPC15array5Array4pushGcE(out, 98);
        return;
      } else {
        if (c === 9) {
          _M0MPC15array5Array4pushGcE(out, 92);
          _M0MPC15array5Array4pushGcE(out, 116);
          return;
        } else {
          if (c === 10) {
            _M0MPC15array5Array4pushGcE(out, 92);
            _M0MPC15array5Array4pushGcE(out, 110);
            return;
          } else {
            if (n === 12) {
              _M0MPC15array5Array4pushGcE(out, 92);
              _M0MPC15array5Array4pushGcE(out, 102);
              return;
            } else {
              if (c === 13) {
                _M0MPC15array5Array4pushGcE(out, 92);
                _M0MPC15array5Array4pushGcE(out, 114);
                return;
              } else {
                if (n < 32 || n === 127) {
                  _M0MPC15array5Array4pushGcE(out, 92);
                  _M0MPC15array5Array4pushGcE(out, 117);
                  const hex = _M0MPC16string6String9to__array("0123456789ABCDEF");
                  _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, n >> 12 & 15));
                  _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, n >> 8 & 15));
                  _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, n >> 4 & 15));
                  _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, n & 15));
                  return;
                } else {
                  _M0MPC15array5Array4pushGcE(out, c);
                  return;
                }
              }
            }
          }
        }
      }
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark27toml__encode__basic__string(s) {
  const out = new _M0TPB5ArrayGcE([34], 1);
  const _bind = _M0MPC16string6String9to__array(s);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      _M0FP212yuxuan_2dfan8moonmark18toml__escape__char(out, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGcE(out, 34);
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
}
function _M0FP212yuxuan_2dfan8moonmark19toml__key__is__bare(key) {
  const chars = _M0MPC16string6String9to__array(key);
  if (_M0MPC15array5Array6lengthGcE(chars) === 0) {
    return false;
  }
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      const ok = c >= 97 && c <= 122 || (c >= 65 && c <= 90 || (c >= 48 && c <= 57 || (c === 95 || c === 45)));
      if (!ok) {
        return false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark17toml__encode__key(key) {
  return _M0FP212yuxuan_2dfan8moonmark19toml__key__is__bare(key) ? key : _M0FP212yuxuan_2dfan8moonmark27toml__encode__basic__string(key);
}
function _M0FP212yuxuan_2dfan8moonmark23toml__encode__key__path(path) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(path)) {
      if (i.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, ".");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17toml__encode__key(_M0MPC15array5Array2atGUiiEE(path, i.val)));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark27toml__is__array__of__tables(value) {
  let items;
  _L: {
    if (value.$tag === 5) {
      const _Array = value;
      const _items = _Array._0;
      items = _items;
      break _L;
    } else {
      return false;
    }
  }
  if (_M0MPC15array5Array6lengthGUiiEE(items) === 0) {
    return false;
  }
  const _bind = items.len;
  const _bind$2 = items.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const item = _bind$2[_];
      if (item.$tag === 6) {
      } else {
        return false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark19format__toml__float(f) {
  return f !== f ? "nan" : f === 1 / 0 ? "inf" : f === -1 / 0 ? "-inf" : f === 0 && 1 / f < 0 ? "-0" : String(f);
}
function _M0FP212yuxuan_2dfan8moonmark19toml__encode__float(f) {
  const s = _M0FP212yuxuan_2dfan8moonmark19format__toml__float(f);
  if (s === "inf" || (s === "-inf" || s === "nan")) {
    return s;
  }
  const chars = _M0MPC16string6String9to__array(s);
  const has_dot_or_exp = new _M0TPB8MutLocalGbE(false);
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c === 46 || (c === 101 || c === 69)) {
        has_dot_or_exp.val = true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return has_dot_or_exp.val ? s : `${s}.0`;
}
function _M0FP212yuxuan_2dfan8moonmark20write__value__inline(sb, value) {
  let table;
  _L: {
    let items;
    _L$2: {
      let s;
      _L$3: {
        let b;
        _L$4: {
          let f;
          _L$5: {
            let i;
            _L$6: {
              let s$2;
              _L$7: {
                switch (value.$tag) {
                  case 0: {
                    const _String = value;
                    const _s = _String._0;
                    s$2 = _s;
                    break _L$7;
                  }
                  case 1: {
                    const _Integer = value;
                    const _i = _Integer._0;
                    i = _i;
                    break _L$6;
                  }
                  case 2: {
                    const _Float = value;
                    const _f = _Float._0;
                    f = _f;
                    break _L$5;
                  }
                  case 3: {
                    const _Boolean = value;
                    const _b = _Boolean._0;
                    b = _b;
                    break _L$4;
                  }
                  case 4: {
                    const _Datetime = value;
                    const _s$2 = _Datetime._0;
                    s = _s$2;
                    break _L$3;
                  }
                  case 5: {
                    const _Array = value;
                    const _items = _Array._0;
                    items = _items;
                    break _L$2;
                  }
                  default: {
                    const _Table = value;
                    const _table = _Table._0;
                    table = _table;
                    break _L;
                  }
                }
              }
              _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark27toml__encode__basic__string(s$2));
              return;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0MPC15int645Int6418to__string_2einner(i, 10));
            return;
          }
          _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19toml__encode__float(f));
          return;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, b ? "true" : "false");
        return;
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, s);
      return;
    }
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "[");
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
        if (i.val > 0) {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, ", ");
        }
        _M0FP212yuxuan_2dfan8moonmark20write__value__inline(sb, _M0MPC15array5Array2atGUiiEE(items, i.val));
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "]");
    return;
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "{ ");
  const keys = _M0FP212yuxuan_2dfan8moonmark18sorted__toml__keys(table);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      if (i.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, ", ");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17toml__encode__key(_M0MPC15array5Array2atGUiiEE(keys, i.val)));
      _M0IPB13StringBuilderPB6Logger13write__string(sb, " = ");
      let v;
      _L$2: {
        _L$3: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _v = _Some;
            v = _v;
            break _L$3;
          }
          break _L$2;
        }
        _M0FP212yuxuan_2dfan8moonmark20write__value__inline(sb, v);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, " }");
}
function _M0FP212yuxuan_2dfan8moonmark16serialize__table(sb, table, path) {
  const keys = _M0FP212yuxuan_2dfan8moonmark18sorted__toml__keys(table);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      let v;
      _L: {
        _L$2: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _v = _Some;
            v = _v;
            break _L$2;
          }
          break _L;
        }
        if (v.$tag === 6) {
        } else {
          if (!_M0FP212yuxuan_2dfan8moonmark27toml__is__array__of__tables(v)) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17toml__encode__key(_M0MPC15array5Array2atGUiiEE(keys, i.val)));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, " = ");
            _M0FP212yuxuan_2dfan8moonmark20write__value__inline(sb, v);
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  i.val = 0;
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      let sub;
      _L: {
        _L$2: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _x = _Some;
            if (_x.$tag === 6) {
              const _Table = _x;
              const _sub = _Table._0;
              sub = _sub;
              break _L$2;
            }
          }
          break _L;
        }
        const sub_path = _M0IPC15array5ArrayPB3Add3addGsE(path, new _M0TPB5ArrayGsE([_M0MPC15array5Array2atGUiiEE(keys, i.val)], 1));
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "[");
        _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark23toml__encode__key__path(sub_path));
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "]\n");
        _M0FP212yuxuan_2dfan8moonmark16serialize__table(sb, sub, sub_path);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  i.val = 0;
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      let v;
      _L: {
        _L$2: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _v = _Some;
            v = _v;
            break _L$2;
          }
          break _L;
        }
        if (_M0FP212yuxuan_2dfan8moonmark27toml__is__array__of__tables(v)) {
          let items;
          _L$3: {
            _L$4: {
              if (v.$tag === 5) {
                const _Array = v;
                const _items = _Array._0;
                items = _items;
                break _L$4;
              }
              break _L$3;
            }
            const sub_path = _M0IPC15array5ArrayPB3Add3addGsE(path, new _M0TPB5ArrayGsE([_M0MPC15array5Array2atGUiiEE(keys, i.val)], 1));
            const j = new _M0TPB8MutLocalGiE(0);
            while (true) {
              if (j.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
                _M0IPB13StringBuilderPB6Logger13write__string(sb, "[[");
                _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark23toml__encode__key__path(sub_path));
                _M0IPB13StringBuilderPB6Logger13write__string(sb, "]]\n");
                let elem;
                _L$5: {
                  _L$6: {
                    const _bind = _M0MPC15array5Array2atGUiiEE(items, j.val);
                    if (_bind.$tag === 6) {
                      const _Table = _bind;
                      const _elem = _Table._0;
                      elem = _elem;
                      break _L$6;
                    }
                    break _L$5;
                  }
                  _M0FP212yuxuan_2dfan8moonmark16serialize__table(sb, elem, sub_path);
                }
                j.val = j.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark15toml__serialize(table) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0FP212yuxuan_2dfan8moonmark16serialize__table(sb, table, new _M0TPB5ArrayGsE([], 0));
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser12new__version(input, version) {
  const raw = _M0MPC16string6String9to__array(input);
  const chars = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  if (_M0MPC15array5Array6lengthGcE(raw) > 0 && _M0MPC15array5Array2atGcE(raw, 0) === 65279) {
    i.val = 1;
  }
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(raw)) {
      if (_M0MPC15array5Array2atGcE(raw, i.val) === 13 && ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(raw) && _M0MPC15array5Array2atGcE(raw, i.val + 1 | 0) === 10)) {
        _M0MPC15array5Array4pushGcE(chars, 10);
        i.val = i.val + 2 | 0;
      } else {
        _M0MPC15array5Array4pushGcE(chars, _M0MPC15array5Array2atGcE(raw, i.val));
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  const _bind = [];
  const root = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind, 0, 0), undefined);
  const _tmp = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const _bind$2 = [];
  const _tmp$2 = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$2, 0, 0), undefined);
  const _bind$3 = [];
  const _tmp$3 = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$3, 0, 0), undefined);
  const _bind$4 = [];
  const _tmp$4 = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$4, 0, 0), undefined);
  const _bind$5 = [];
  return new _M0TP212yuxuan_2dfan8moonmark10TomlParser(chars, 0, version, root, root, _tmp, _tmp$2, _tmp$3, _tmp$4, _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$5, 0, 0), undefined));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) {
  return self.pos >= _M0MPC15array5Array6lengthGcE(self.chars);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGcE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGcRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGsE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGsRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self) {
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) ? -1 : _M0MPC15array5Array2atGcE(self.chars, self.pos);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, c) {
  let x;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
    if (_bind === -1) {
      return false;
    } else {
      const _Some = _bind;
      const _x = _Some;
      x = _x;
      break _L;
    }
  }
  return x === c;
}
function _M0FP212yuxuan_2dfan8moonmark17is__toml__control(c) {
  const n = c;
  return n < 32 && (n !== 9 && n !== 10) || n === 127;
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser13skip__comment(self) {
  self.pos = self.pos + 1 | 0;
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) && _M0MPC15array5Array2atGcE(self.chars, self.pos) !== 10) {
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in comment");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      self.pos = self.pos + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self) {
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 32 || _M0MPC15array5Array2atGcE(self.chars, self.pos) === 9)) {
      self.pos = self.pos + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17expect__line__end(self) {
  _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 35)) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser13skip__comment(self);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
    return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
  }
  if (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 10) {
    self.pos = self.pos + 1 | 0;
    return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected end of line");
}
function _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, s) {
  const _bind = _M0MPC16string6String9to__array(s);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      _M0MPC15array5Array4pushGcE(out, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(path) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(path)) {
      if (i.val > 0) {
        _M0MPC15array5Array4pushGcE(out, 47);
      }
      _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array2atGUiiEE(path, i.val).name.length, 10));
      _M0MPC15array5Array4pushGcE(out, 58);
      _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0MPC15array5Array2atGUiiEE(path, i.val).name);
      _M0MPC15array5Array4pushGcE(out, 35);
      _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array2atGUiiEE(path, i.val).index, 10));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser15resolve__parent(self, parts) {
  const parent = new _M0TPB8MutLocalGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEE(self.root);
  const path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(parts)) {
      const seg = _M0MPC15array5Array2atGUiiEE(parts, i.val);
      let arr;
      _L: {
        _L$2: {
          let table;
          _L$3: {
            _L$4: {
              const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent.val, seg);
              if (_bind === undefined) {
                const _bind$2 = [];
                const table$2 = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind$2, 0, 0), undefined);
                _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent.val, seg, new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table$2));
                parent.val = table$2;
                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, -1));
              } else {
                const _Some = _bind;
                const _x = _Some;
                switch (_x.$tag) {
                  case 6: {
                    const _Table = _x;
                    const _table = _Table._0;
                    table = _table;
                    break _L$4;
                  }
                  case 5: {
                    const _Array = _x;
                    const _arr = _Array._0;
                    arr = _arr;
                    break _L$2;
                  }
                  default: {
                    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is already defined as a value`);
                    if (_bind$2.$tag === 1) {
                      const _ok = _bind$2;
                      _ok._0;
                    } else {
                      return _bind$2;
                    }
                  }
                }
              }
              break _L$3;
            }
            const seg_path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
            const _bind = path.len;
            const _bind$2 = path.buf;
            let _tmp = 0;
            while (true) {
              const _ = _tmp;
              if (_ < _bind) {
                const s = _bind$2[_];
                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(seg_path, s);
                _tmp = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(seg_path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, -1));
            if (_M0MPB3Map8containsGsbE(self.inline, _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(seg_path))) {
              const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an inline table`);
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                return _bind$3;
              }
            }
            parent.val = table;
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, -1));
          }
          break _L;
        }
        if (_M0MPC15array5Array6lengthGUiiEE(arr) === 0) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an empty array`);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        }
        let table;
        _L$3: {
          _L$4: {
            const _bind = _M0MPC15array5Array2atGUiiEE(arr, _M0MPC15array5Array6lengthGUiiEE(arr) - 1 | 0);
            if (_bind.$tag === 6) {
              const _Table = _bind;
              const _table = _Table._0;
              table = _table;
              break _L$4;
            } else {
              const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an array of values, not tables`);
              if (_bind$2.$tag === 1) {
                const _ok = _bind$2;
                _ok._0;
              } else {
                return _bind$2;
              }
            }
            break _L$3;
          }
          const seg_path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
          const _bind = path.len;
          const _bind$2 = path.buf;
          let _tmp = 0;
          while (true) {
            const _ = _tmp;
            if (_ < _bind) {
              const s = _bind$2[_];
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(seg_path, s);
              _tmp = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(seg_path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, _M0MPC15array5Array6lengthGUiiEE(arr) - 1 | 0));
          if (_M0MPB3Map8containsGsbE(self.inline, _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(seg_path))) {
            const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an inline table`);
            if (_bind$3.$tag === 1) {
              const _ok = _bind$3;
              _ok._0;
            } else {
              return _bind$3;
            }
          }
          parent.val = table;
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, _M0MPC15array5Array6lengthGUiiEE(arr) - 1 | 0));
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGURPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueERPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegEERPC15error5ErrorE2Ok({ _0: parent.val, _1: path });
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser19enter__array__table(self, parts) {
  let parent;
  let path;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser15resolve__parent(self, parts);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    const _parent = _bind$2._0;
    const _path = _bind$2._1;
    parent = _parent;
    path = _path;
    break _L;
  }
  const last = _M0MPC15array5Array2atGUiiEE(parts, _M0MPC15array5Array6lengthGUiiEE(parts) - 1 | 0);
  const full = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const _bind = path.len;
  const _bind$2 = path.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const seg = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(full, seg);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const arr_path = _M0IPC15array5ArrayPB3Add3addGsE(full, new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(last, -1)], 1));
  const arr_enc = _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(arr_path);
  let arr;
  _L$2: {
    const _bind$3 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent, last);
    if (_bind$3 === undefined) {
      const _bind$4 = [];
      const table = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind$4, 0, 0), undefined);
      const arr$2 = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9TomlValueE([new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table)], 1);
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent, last, new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array(arr$2));
      _M0MPB3Map3setGsiE(self.arrays, arr_enc, 1);
      self.current = table;
      self.current_path = _M0IPC15array5ArrayPB3Add3addGsE(full, new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(last, 0)], 1));
      return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
    } else {
      const _Some = _bind$3;
      const _x = _Some;
      if (_x.$tag === 5) {
        const _Array = _x;
        const _arr = _Array._0;
        arr = _arr;
        break _L$2;
      } else {
        return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${last}' is already defined`);
      }
    }
  }
  if (!_M0MPB3Map8containsGsiE(self.arrays, arr_enc)) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${last}' is an array, not an array of tables`);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
  }
  const count = _M0MPB3Map2atGsiE(self.arrays, arr_enc);
  const _bind$3 = [];
  const table = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind$3, 0, 0), undefined);
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(arr, new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table));
  _M0MPB3Map3setGsiE(self.arrays, arr_enc, count + 1 | 0);
  self.current = table;
  self.current_path = _M0IPC15array5ArrayPB3Add3addGsE(full, new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(last, count)], 1));
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser12enter__table(self, parts) {
  let parent;
  let path;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser15resolve__parent(self, parts);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    const _parent = _bind$2._0;
    const _path = _bind$2._1;
    parent = _parent;
    path = _path;
    break _L;
  }
  const last = _M0MPC15array5Array2atGUiiEE(parts, _M0MPC15array5Array6lengthGUiiEE(parts) - 1 | 0);
  const full = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const _bind = path.len;
  const _bind$2 = path.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const seg = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(full, seg);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(full, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(last, -1));
  const enc = _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(full);
  let table;
  _L$2: {
    const _bind$3 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent, last);
    if (_bind$3 === undefined) {
      const _bind$4 = [];
      const table$2 = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind$4, 0, 0), undefined);
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(parent, last, new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table$2));
      _M0MPB3Map3setGsbE(self.defined, enc, true);
      self.current = table$2;
      self.current_path = full;
      return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
    } else {
      const _Some = _bind$3;
      const _x = _Some;
      if (_x.$tag === 6) {
        const _Table = _x;
        const _table = _Table._0;
        table = _table;
        break _L$2;
      } else {
        return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${last}' is already defined as a value`);
      }
    }
  }
  if (_M0MPB3Map8containsGsbE(self.defined, enc)) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `table '${last}' is already defined`);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
  }
  if (_M0MPB3Map8containsGsbE(self.dotted, enc)) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `table '${last}' was defined by a dotted key`);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
  }
  if (_M0MPB3Map8containsGsbE(self.inline, enc)) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `table '${last}' is an inline table`);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
  }
  _M0MPB3Map3setGsbE(self.defined, enc, true);
  self.current = table;
  self.current_path = full;
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0FP212yuxuan_2dfan8moonmark19is__bare__key__char(c) {
  return c >= 97 && c <= 122 || (c >= 65 && c <= 90 || (c >= 48 && c <= 57 || (c === 95 || c === 45)));
}
function _M0FP212yuxuan_2dfan8moonmark15is__digit__char(c) {
  return c >= 48 && c <= 57;
}
function _M0FP212yuxuan_2dfan8moonmark10hex__value(c) {
  return _M0FP212yuxuan_2dfan8moonmark15is__digit__char(c) ? c - 48 | 0 : c >= 97 && c <= 102 ? (c - 97 | 0) + 10 | 0 : (c - 65 | 0) + 10 | 0;
}
function _M0FP212yuxuan_2dfan8moonmark13is__hex__char(c) {
  return _M0FP212yuxuan_2dfan8moonmark15is__digit__char(c) || (c >= 97 && c <= 102 || c >= 65 && c <= 70);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__unicode__escape(self, n) {
  const value = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      _L: {
        _L$2: {
          let c;
          _L$3: {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
            if (_bind === -1) {
              break _L$2;
            } else {
              const _Some = _bind;
              const _c = _Some;
              if (_M0FP212yuxuan_2dfan8moonmark13is__hex__char(_c)) {
                c = _c;
                break _L$3;
              } else {
                break _L$2;
              }
            }
          }
          value.val = (Math.imul(value.val, 16) | 0) + _M0FP212yuxuan_2dfan8moonmark10hex__value(c) | 0;
          self.pos = self.pos + 1 | 0;
          i.val = i.val + 1 | 0;
          break _L;
        }
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "invalid unicode escape");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      continue;
    } else {
      break;
    }
  }
  if (value.val >= 55296 && value.val <= 57343 || value.val > 1114111) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unicode escape is not a scalar value");
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  let c;
  _L: {
    const _bind = _M0MPC13int3Int8to__char(value.val);
    if (_bind === -1) {
      return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGcE(self, "unicode escape is not a scalar value");
    } else {
      const _Some = _bind;
      const _c = _Some;
      c = _c;
      break _L;
    }
  }
  return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(c);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__escape(self) {
  self.pos = self.pos + 1 | 0;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
    if (_bind === -1) {
      break _L;
    } else {
      const _Some = _bind;
      const _x = _Some;
      switch (_x) {
        case 98: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(8);
        }
        case 116: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(9);
        }
        case 110: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(10);
        }
        case 102: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(12);
        }
        case 114: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(13);
        }
        case 34: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(34);
        }
        case 92: {
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(92);
        }
        case 117: {
          self.pos = self.pos + 1 | 0;
          return _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__unicode__escape(self, 4);
        }
        case 85: {
          self.pos = self.pos + 1 | 0;
          return _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__unicode__escape(self, 8);
        }
        case 101: {
          if (_M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(self.version, 0)) {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "invalid escape sequence");
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              _ok._0;
            } else {
              return _bind$2;
            }
          }
          self.pos = self.pos + 1 | 0;
          return new _M0DTPC16result6ResultGcRPC15error5ErrorE2Ok(27);
        }
        case 120: {
          if (_M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(self.version, 0)) {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "invalid escape sequence");
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              _ok._0;
            } else {
              return _bind$2;
            }
          }
          self.pos = self.pos + 1 | 0;
          return _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__unicode__escape(self, 2);
        }
        default: {
          break _L;
        }
      }
    }
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGcE(self, "invalid escape sequence");
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17count__quote__run(self, quote) {
  const n = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((self.pos + n.val | 0) < _M0MPC15array5Array6lengthGcE(self.chars) && _M0MPC15array5Array2atGcE(self.chars, self.pos + n.val | 0) === quote) {
      n.val = n.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, offset) {
  const p = self.pos + offset | 0;
  return p >= _M0MPC15array5Array6lengthGcE(self.chars) ? -1 : _M0MPC15array5Array2atGcE(self.chars, p);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser23parse__multiline__basic(self) {
  self.pos = self.pos + 3 | 0;
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 10)) {
    self.pos = self.pos + 1 | 0;
  }
  const out = new _M0TPB5ArrayGcE([], 0);
  while (true) {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated multi-line string");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
    const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
    if (c === 34) {
      const run = _M0MP212yuxuan_2dfan8moonmark10TomlParser17count__quote__run(self, 34);
      if (run < 3) {
        const i = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (i.val < run) {
            _M0MPC15array5Array4pushGcE(out, 34);
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        self.pos = self.pos + run | 0;
      } else {
        if (run === 3) {
          self.pos = self.pos + 3 | 0;
          return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
        } else {
          if (run === 4) {
            _M0MPC15array5Array4pushGcE(out, 34);
            self.pos = self.pos + 4 | 0;
            return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
          } else {
            if (run === 5) {
              _M0MPC15array5Array4pushGcE(out, 34);
              _M0MPC15array5Array4pushGcE(out, 34);
              self.pos = self.pos + 5 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            } else {
              self.pos = self.pos + 3 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            }
          }
        }
      }
    } else {
      if (c === 92) {
        _L: {
          _L$2: {
            _L$3: {
              _L$4: {
                const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
                if (_bind === -1) {
                  break _L$2;
                } else {
                  const _Some = _bind;
                  const _x = _Some;
                  switch (_x) {
                    case 32: {
                      break _L$4;
                    }
                    case 9: {
                      break _L$4;
                    }
                    case 10: {
                      self.pos = self.pos + 2 | 0;
                      while (true) {
                        if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 32 || (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 9 || _M0MPC15array5Array2atGcE(self.chars, self.pos) === 10))) {
                          self.pos = self.pos + 1 | 0;
                          continue;
                        } else {
                          break;
                        }
                      }
                      break;
                    }
                    default: {
                      break _L$2;
                    }
                  }
                }
                break _L$3;
              }
              const j = new _M0TPB8MutLocalGiE(self.pos + 1 | 0);
              while (true) {
                if (j.val < _M0MPC15array5Array6lengthGcE(self.chars) && (_M0MPC15array5Array2atGcE(self.chars, j.val) === 32 || _M0MPC15array5Array2atGcE(self.chars, j.val) === 9)) {
                  j.val = j.val + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              if (j.val < _M0MPC15array5Array6lengthGcE(self.chars) && _M0MPC15array5Array2atGcE(self.chars, j.val) === 10) {
                self.pos = j.val + 1 | 0;
                while (true) {
                  if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 32 || (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 9 || _M0MPC15array5Array2atGcE(self.chars, self.pos) === 10))) {
                    self.pos = self.pos + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
              } else {
                const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "invalid escape sequence");
                if (_bind.$tag === 1) {
                  const _ok = _bind;
                  _ok._0;
                } else {
                  return _bind;
                }
              }
            }
            break _L;
          }
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__escape(self);
          let e;
          if (_bind.$tag === 1) {
            const _ok = _bind;
            e = _ok._0;
          } else {
            return _bind;
          }
          _M0MPC15array5Array4pushGcE(out, e);
        }
      } else {
        if (c === 10) {
          _M0MPC15array5Array4pushGcE(out, 10);
          self.pos = self.pos + 1 | 0;
        } else {
          if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in string");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          }
          _M0MPC15array5Array4pushGcE(out, c);
          self.pos = self.pos + 1 | 0;
        }
      }
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser20parse__basic__string(self, multiline_ok) {
  _L: {
    _L$2: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
      if (_bind === -1) {
        break _L$2;
      } else {
        const _Some = _bind;
        const _x = _Some;
        if (_x === 34) {
          _L$3: {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 2);
            if (_bind$2 === -1) {
              break _L$3;
            } else {
              const _Some$2 = _bind$2;
              const _x$2 = _Some$2;
              if (_x$2 === 34) {
                if (!multiline_ok) {
                  const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "multi-line strings cannot be keys");
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
                const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser23parse__multiline__basic(self);
                let _tmp;
                if (_bind$3.$tag === 1) {
                  const _ok = _bind$3;
                  _tmp = _ok._0;
                } else {
                  return _bind$3;
                }
                return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_tmp);
              } else {
                break _L$3;
              }
            }
          }
        } else {
          break _L$2;
        }
      }
      break _L;
    }
  }
  self.pos = self.pos + 1 | 0;
  const out = new _M0TPB5ArrayGcE([], 0);
  while (true) {
    let c;
    _L$2: {
      _L$3: {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
        if (_bind === -1) {
          const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated string");
          if (_bind$2.$tag === 1) {
            const _ok = _bind$2;
            _ok._0;
          } else {
            return _bind$2;
          }
        } else {
          const _Some = _bind;
          const _x = _Some;
          switch (_x) {
            case 34: {
              self.pos = self.pos + 1 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            }
            case 10: {
              const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated string");
              if (_bind$2.$tag === 1) {
                const _ok = _bind$2;
                _ok._0;
              } else {
                return _bind$2;
              }
              break;
            }
            case 92: {
              const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__escape(self);
              let c$2;
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                c$2 = _ok._0;
              } else {
                return _bind$3;
              }
              _M0MPC15array5Array4pushGcE(out, c$2);
              break;
            }
            default: {
              c = _x;
              break _L$3;
            }
          }
        }
        break _L$2;
      }
      if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in string");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      _M0MPC15array5Array4pushGcE(out, c);
      self.pos = self.pos + 1 | 0;
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser25parse__multiline__literal(self) {
  self.pos = self.pos + 3 | 0;
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 10)) {
    self.pos = self.pos + 1 | 0;
  }
  const out = new _M0TPB5ArrayGcE([], 0);
  while (true) {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated multi-line string");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
    const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
    if (c === 39) {
      const run = _M0MP212yuxuan_2dfan8moonmark10TomlParser17count__quote__run(self, 39);
      if (run < 3) {
        const i = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (i.val < run) {
            _M0MPC15array5Array4pushGcE(out, 39);
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        self.pos = self.pos + run | 0;
      } else {
        if (run === 3) {
          self.pos = self.pos + 3 | 0;
          return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
        } else {
          if (run === 4) {
            _M0MPC15array5Array4pushGcE(out, 39);
            self.pos = self.pos + 4 | 0;
            return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
          } else {
            if (run === 5) {
              _M0MPC15array5Array4pushGcE(out, 39);
              _M0MPC15array5Array4pushGcE(out, 39);
              self.pos = self.pos + 5 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            } else {
              self.pos = self.pos + 3 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            }
          }
        }
      }
    } else {
      if (c === 10) {
        _M0MPC15array5Array4pushGcE(out, 10);
        self.pos = self.pos + 1 | 0;
      } else {
        if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in string");
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        }
        _M0MPC15array5Array4pushGcE(out, c);
        self.pos = self.pos + 1 | 0;
      }
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__literal__string(self, multiline_ok) {
  _L: {
    _L$2: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
      if (_bind === -1) {
        break _L$2;
      } else {
        const _Some = _bind;
        const _x = _Some;
        if (_x === 39) {
          _L$3: {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 2);
            if (_bind$2 === -1) {
              break _L$3;
            } else {
              const _Some$2 = _bind$2;
              const _x$2 = _Some$2;
              if (_x$2 === 39) {
                if (!multiline_ok) {
                  const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "multi-line strings cannot be keys");
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
                const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser25parse__multiline__literal(self);
                let _tmp;
                if (_bind$3.$tag === 1) {
                  const _ok = _bind$3;
                  _tmp = _ok._0;
                } else {
                  return _bind$3;
                }
                return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_tmp);
              } else {
                break _L$3;
              }
            }
          }
        } else {
          break _L$2;
        }
      }
      break _L;
    }
  }
  self.pos = self.pos + 1 | 0;
  const out = new _M0TPB5ArrayGcE([], 0);
  while (true) {
    let c;
    _L$2: {
      _L$3: {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
        if (_bind === -1) {
          const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated string");
          if (_bind$2.$tag === 1) {
            const _ok = _bind$2;
            _ok._0;
          } else {
            return _bind$2;
          }
        } else {
          const _Some = _bind;
          const _x = _Some;
          switch (_x) {
            case 39: {
              self.pos = self.pos + 1 | 0;
              return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
            }
            case 10: {
              const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated string");
              if (_bind$2.$tag === 1) {
                const _ok = _bind$2;
                _ok._0;
              } else {
                return _bind$2;
              }
              break;
            }
            default: {
              c = _x;
              break _L$3;
            }
          }
        }
        break _L$2;
      }
      if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in string");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      _M0MPC15array5Array4pushGcE(out, c);
      self.pos = self.pos + 1 | 0;
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser16parse__key__part(self) {
  _L: {
    let c;
    _L$2: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
      if (_bind === -1) {
        break _L;
      } else {
        const _Some = _bind;
        const _x = _Some;
        switch (_x) {
          case 34: {
            return _M0MP212yuxuan_2dfan8moonmark10TomlParser20parse__basic__string(self, false);
          }
          case 39: {
            return _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__literal__string(self, false);
          }
          default: {
            if (_M0FP212yuxuan_2dfan8moonmark19is__bare__key__char(_x)) {
              c = _x;
              break _L$2;
            } else {
              break _L;
            }
          }
        }
      }
    }
    const out = new _M0TPB5ArrayGcE([], 0);
    while (true) {
      if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) && _M0FP212yuxuan_2dfan8moonmark19is__bare__key__char(_M0MPC15array5Array2atGcE(self.chars, self.pos))) {
        _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(self.chars, self.pos));
        self.pos = self.pos + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGsE(self, "expected a key");
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__dotted__key(self) {
  const parts = new _M0TPB5ArrayGsE([], 0);
  while (true) {
    _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser16parse__key__part(self);
    let part;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      part = _ok._0;
    } else {
      return _bind;
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, part);
    _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 46)) {
      self.pos = self.pos + 1 | 0;
      continue;
    }
    break;
  }
  return new _M0DTPC16result6ResultGRPB5ArrayGsERPC15error5ErrorE2Ok(parts);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__header(self) {
  self.pos = self.pos + 1 | 0;
  const is_array = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 91);
  if (is_array) {
    self.pos = self.pos + 1 | 0;
  }
  _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__dotted__key(self);
  let parts;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    parts = _ok._0;
  } else {
    return _bind;
  }
  _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 93)) {
    self.pos = self.pos + 1 | 0;
  } else {
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected ']' after table name");
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
  }
  if (is_array) {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 93)) {
      self.pos = self.pos + 1 | 0;
    } else {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected ']]' after array table name");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    return _M0MP212yuxuan_2dfan8moonmark10TomlParser19enter__array__table(self, parts);
  } else {
    return _M0MP212yuxuan_2dfan8moonmark10TomlParser12enter__table(self, parts);
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser14assign__dotted(self, table, base_path, parts, value) {
  const target = new _M0TPB8MutLocalGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEE(table);
  const path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const _bind = base_path.len;
  const _bind$2 = base_path.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const seg = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, seg);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(parts)) {
      const seg = _M0MPC15array5Array2atGUiiEE(parts, i.val);
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(seg, -1));
      const enc = _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(path);
      let next;
      _L: {
        _L$2: {
          const _bind$3 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(target.val, seg);
          if (_bind$3 === undefined) {
            const _bind$4 = [];
            const next$2 = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind$4, 0, 0), undefined);
            _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(target.val, seg, new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(next$2));
            _M0MPB3Map3setGsbE(self.dotted, enc, true);
            target.val = next$2;
          } else {
            const _Some = _bind$3;
            const _x = _Some;
            switch (_x.$tag) {
              case 6: {
                const _Table = _x;
                const _next = _Table._0;
                next = _next;
                break _L$2;
              }
              case 5: {
                const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an array, not a table`);
                if (_bind$4.$tag === 1) {
                  const _ok = _bind$4;
                  _ok._0;
                } else {
                  return _bind$4;
                }
                break;
              }
              default: {
                const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is already defined as a value`);
                if (_bind$5.$tag === 1) {
                  const _ok = _bind$5;
                  _ok._0;
                } else {
                  return _bind$5;
                }
              }
            }
          }
          break _L;
        }
        if (_M0MPB3Map8containsGsbE(self.inline, enc)) {
          const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `'${seg}' is an inline table`);
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            _ok._0;
          } else {
            return _bind$3;
          }
        }
        if (_M0MPB3Map8containsGsbE(self.defined, enc)) {
          const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `cannot extend table '${seg}' defined by a [table] header with a dotted key`);
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            _ok._0;
          } else {
            return _bind$3;
          }
        }
        target.val = next;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const last = _M0MPC15array5Array2atGUiiEE(parts, _M0MPC15array5Array6lengthGUiiEE(parts) - 1 | 0);
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(last, -1));
  if (_M0MPB3Map8containsGsRP212yuxuan_2dfan8moonmark9TomlValueE(target.val, last)) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `duplicate key '${last}'`);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
  }
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(_M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(target.val, last, value));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser15skip__array__ws(self) {
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (c === 32 || (c === 9 || c === 10)) {
        self.pos = self.pos + 1 | 0;
      } else {
        if (c === 35) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser13skip__comment(self);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        } else {
          if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in array");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          } else {
            return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self) {
  if (_M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(self.version, 0)) {
    _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
    return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
  }
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (c === 32 || (c === 9 || c === 10)) {
        self.pos = self.pos + 1 | 0;
      } else {
        if (c === 35) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser13skip__comment(self);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        } else {
          if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character in inline table");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          } else {
            return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, word) {
  const chars = _M0MPC16string6String9to__array(word);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      _L: {
        _L$2: {
          let c;
          _L$3: {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
            if (_bind === -1) {
              break _L$2;
            } else {
              const _Some = _bind;
              const _c = _Some;
              c = _c;
              break _L$3;
            }
          }
          if (c === _M0MPC15array5Array2atGcE(chars, i.val)) {
            self.pos = self.pos + 1 | 0;
            i.val = i.val + 1 | 0;
          } else {
            break _L$2;
          }
          break _L;
        }
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `expected '${word}'`);
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      continue;
    } else {
      break;
    }
  }
  let c;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
    if (_bind === -1) {
      return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
    } else {
      const _Some = _bind;
      const _c = _Some;
      if (_M0FP212yuxuan_2dfan8moonmark19is__bare__key__char(_c)) {
        c = _c;
        break _L;
      } else {
        return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
      }
    }
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `unexpected character after '${word}'`);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__date(self) {
  if ((self.pos + 4 | 0) >= _M0MPC15array5Array6lengthGcE(self.chars)) {
    return false;
  }
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < 4) {
      if (!_M0FP212yuxuan_2dfan8moonmark15is__digit__char(_M0MPC15array5Array2atGcE(self.chars, self.pos + i.val | 0))) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC15array5Array2atGcE(self.chars, self.pos + 4 | 0) === 45;
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__time(self) {
  if ((self.pos + 2 | 0) >= _M0MPC15array5Array6lengthGcE(self.chars)) {
    return false;
  }
  return _M0FP212yuxuan_2dfan8moonmark15is__digit__char(_M0MPC15array5Array2atGcE(self.chars, self.pos)) && (_M0FP212yuxuan_2dfan8moonmark15is__digit__char(_M0MPC15array5Array2atGcE(self.chars, self.pos + 1 | 0)) && _M0MPC15array5Array2atGcE(self.chars, self.pos + 2 | 0) === 58);
}
function _M0FP212yuxuan_2dfan8moonmark8pad__int(n, width) {
  const s = _M0MPC13int3Int18to__string_2einner(n, 10);
  if (s.length >= width) {
    return s;
  }
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(s.length);
  while (true) {
    if (i.val < width) {
      _M0MPC15array5Array4pushGcE(out, 48);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, s);
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
}
function _M0FP212yuxuan_2dfan8moonmark15days__in__month(year, month) {
  switch (month) {
    case 1: {
      return 31;
    }
    case 3: {
      return 31;
    }
    case 5: {
      return 31;
    }
    case 7: {
      return 31;
    }
    case 8: {
      return 31;
    }
    case 10: {
      return 31;
    }
    case 12: {
      return 31;
    }
    case 4: {
      return 30;
    }
    case 6: {
      return 30;
    }
    case 9: {
      return 30;
    }
    case 11: {
      return 30;
    }
    case 2: {
      let _tmp;
      if (4 === 0) {
        $panic();
      }
      if ((year % 4 | 0) === 0) {
        let _tmp$2;
        if (100 === 0) {
          $panic();
        }
        if ((year % 100 | 0) !== 0) {
          _tmp$2 = true;
        } else {
          if (400 === 0) {
            $panic();
          }
          _tmp$2 = (year % 400 | 0) === 0;
        }
        _tmp = _tmp$2;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        return 29;
      } else {
        return 28;
      }
    }
    default: {
      return 0;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark14validate__date(year, month, day) {
  if (month < 1 || month > 12) {
    return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure("month out of range (01-12)"));
  }
  if (day < 1 || day > _M0FP212yuxuan_2dfan8moonmark15days__in__month(year, month)) {
    return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure("day out of range for month"));
  } else {
    return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser12expect__char(self, c) {
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, c)) {
    self.pos = self.pos + 1 | 0;
    return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
  } else {
    const _bind = [c];
    return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, `expected '${_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(_bind, 0, 1))}'`);
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, n) {
  const value = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self) || !_M0FP212yuxuan_2dfan8moonmark15is__digit__char(_M0MPC15array5Array2atGcE(self.chars, self.pos))) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected a digit");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      value.val = (Math.imul(value.val, 10) | 0) + (_M0MPC15array5Array2atGcE(self.chars, self.pos) - 48 | 0) | 0;
      self.pos = self.pos + 1 | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGiRPC15error5ErrorE2Ok(value.val);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__offset(self) {
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 90) || _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 122)) {
    self.pos = self.pos + 1 | 0;
    return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok("Z");
  }
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 43) || _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 45)) {
    const sign = _M0MPC15array5Array2atGcE(self.chars, self.pos);
    self.pos = self.pos + 1 | 0;
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
    let hour;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      hour = _ok._0;
    } else {
      return _bind;
    }
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12expect__char(self, 58);
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
    let minute;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      minute = _ok._0;
    } else {
      return _bind$3;
    }
    if (hour > 23) {
      const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "offset hour out of range (00-23)");
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _ok._0;
      } else {
        return _bind$4;
      }
    }
    if (minute > 59) {
      const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "offset minute out of range (00-59)");
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _ok._0;
      } else {
        return _bind$4;
      }
    }
    const _bind$4 = [sign];
    return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(`${_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(_bind$4, 0, 1))}${_M0FP212yuxuan_2dfan8moonmark8pad__int(hour, 2)}:${_M0FP212yuxuan_2dfan8moonmark8pad__int(minute, 2)}`);
  }
  return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok("");
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser18scan__digits__with(self, is_digit) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const any = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (is_digit(c)) {
        _M0MPC15array5Array4pushGcE(out, c);
        self.pos = self.pos + 1 | 0;
        any.val = true;
      } else {
        if (c === 95 && any.val) {
          let next_ok;
          let n;
          _L: {
            _L$2: {
              const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
              if (_bind === -1) {
                next_ok = false;
              } else {
                const _Some = _bind;
                const _n = _Some;
                n = _n;
                break _L$2;
              }
              break _L;
            }
            next_ok = is_digit(n);
          }
          if (next_ok) {
            self.pos = self.pos + 1 | 0;
          } else {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "underscore must be between digits");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          }
        } else {
          break;
        }
      }
      continue;
    } else {
      break;
    }
  }
  if (!any.val) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected a digit");
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser21scan__digits__decimal(self) {
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser18scan__digits__with(self, (c) => _M0FP212yuxuan_2dfan8moonmark15is__digit__char(c));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__time__part(self) {
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
  let hour;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    hour = _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12expect__char(self, 58);
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
  let minute;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    minute = _ok._0;
  } else {
    return _bind$3;
  }
  if (hour > 23) {
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "hour out of range (00-23)");
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      _ok._0;
    } else {
      return _bind$4;
    }
  }
  if (minute > 59) {
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "minute out of range (00-59)");
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      _ok._0;
    } else {
      return _bind$4;
    }
  }
  const text = new _M0TPB8MutLocalGsE(`${_M0FP212yuxuan_2dfan8moonmark8pad__int(hour, 2)}:${_M0FP212yuxuan_2dfan8moonmark8pad__int(minute, 2)}`);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 58)) {
    self.pos = self.pos + 1 | 0;
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
    let second;
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      second = _ok._0;
    } else {
      return _bind$4;
    }
    if (second > 59) {
      const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "second out of range (00-59)");
      if (_bind$5.$tag === 1) {
        const _ok = _bind$5;
        _ok._0;
      } else {
        return _bind$5;
      }
    }
    text.val = `${text.val}:${_M0FP212yuxuan_2dfan8moonmark8pad__int(second, 2)}`;
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 46)) {
      self.pos = self.pos + 1 | 0;
      const _tmp = text.val;
      const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser21scan__digits__decimal(self);
      let _tmp$2;
      if (_bind$5.$tag === 1) {
        const _ok = _bind$5;
        _tmp$2 = _ok._0;
      } else {
        return _bind$5;
      }
      text.val = `${_tmp}.${_tmp$2}`;
    }
  } else {
    if (_M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(self.version, 1)) {
      text.val = `${text.val}:00`;
    } else {
      const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "seconds are required in TOML v1.0 times");
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _ok._0;
      } else {
        return _bind$4;
      }
    }
  }
  return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(text.val);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser15peek__digit__at(self, offset) {
  let c;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, offset);
    if (_bind === -1) {
      return false;
    } else {
      const _Some = _bind;
      const _c = _Some;
      c = _c;
      break _L;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark15is__digit__char(c);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser15parse__datetime(self) {
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 4);
  let year;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    year = _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12expect__char(self, 45);
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
  let month;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    month = _ok._0;
  } else {
    return _bind$3;
  }
  const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12expect__char(self, 45);
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser19scan__fixed__digits(self, 2);
  let day;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    day = _ok._0;
  } else {
    return _bind$5;
  }
  const _bind$6 = _M0FP212yuxuan_2dfan8moonmark14validate__date(year, month, day);
  if (_bind$6.$tag === 1) {
    const _ok = _bind$6;
    _ok._0;
  } else {
    return _bind$6;
  }
  const text = new _M0TPB8MutLocalGsE(`${_M0FP212yuxuan_2dfan8moonmark8pad__int(year, 4)}-${_M0FP212yuxuan_2dfan8moonmark8pad__int(month, 2)}-${_M0FP212yuxuan_2dfan8moonmark8pad__int(day, 2)}`);
  const has_time = new _M0TPB8MutLocalGbE(false);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 84) || _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 116)) {
    self.pos = self.pos + 1 | 0;
    has_time.val = true;
  } else {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 32) && _M0MP212yuxuan_2dfan8moonmark10TomlParser15peek__digit__at(self, 1)) {
      self.pos = self.pos + 1 | 0;
      has_time.val = true;
    }
  }
  if (!has_time.val) {
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue8Datetime(text.val));
  }
  const _tmp = text.val;
  const _bind$7 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__time__part(self);
  let _tmp$2;
  if (_bind$7.$tag === 1) {
    const _ok = _bind$7;
    _tmp$2 = _ok._0;
  } else {
    return _bind$7;
  }
  text.val = `${_tmp}T${_tmp$2}`;
  const _tmp$3 = text.val;
  const _bind$8 = _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__offset(self);
  let _tmp$4;
  if (_bind$8.$tag === 1) {
    const _ok = _bind$8;
    _tmp$4 = _ok._0;
  } else {
    return _bind$8;
  }
  text.val = `${_tmp$3}${_tmp$4}`;
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue8Datetime(text.val));
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__local__time(self) {
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__time__part(self);
  let _tmp;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp = _ok._0;
  } else {
    return _bind;
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue8Datetime(_tmp));
}
function _M0FP212yuxuan_2dfan8moonmark22parse__double__checked(s) {
  let _try_err;
  _L: {
    const _bind = _M0FPC28internal7strconv13parse__double(new _M0TPC16string10StringView(s, 0, s.length));
    let _tmp;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _tmp = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return new _M0DTPB6ResultGdsE2Ok(_tmp);
  }
  return new _M0DTPB6ResultGdsE3Err("float out of range");
}
function _M0FP212yuxuan_2dfan8moonmark21parse__int64__checked(s, radix) {
  let _try_err;
  _L: {
    const _bind = _M0FPC28internal7strconv20parse__int64_2einner(new _M0TPC16string10StringView(s, 0, s.length), radix);
    let _tmp;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _tmp = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return new _M0DTPB6ResultGlsE2Ok(_tmp);
  }
  return new _M0DTPB6ResultGlsE3Err("integer out of range");
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__radix__int(self, base) {
  self.pos = self.pos + 2 | 0;
  let digits;
  switch (base) {
    case 16: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser18scan__digits__with(self, (c) => _M0FP212yuxuan_2dfan8moonmark13is__hex__char(c));
      if (_bind.$tag === 1) {
        const _ok = _bind;
        digits = _ok._0;
      } else {
        return _bind;
      }
      break;
    }
    case 8: {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser18scan__digits__with(self, (c) => c >= 48 && c <= 55);
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        digits = _ok._0;
      } else {
        return _bind$2;
      }
      break;
    }
    default: {
      const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser18scan__digits__with(self, (c) => c === 48 || c === 49);
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        digits = _ok._0;
      } else {
        return _bind$3;
      }
    }
  }
  let msg;
  _L: {
    let v;
    _L$2: {
      const _bind$4 = _M0FP212yuxuan_2dfan8moonmark21parse__int64__checked(digits, base);
      if (_bind$4.$tag === 1) {
        const _Ok = _bind$4;
        const _v = _Ok._0;
        v = _v;
        break _L$2;
      } else {
        const _Err = _bind$4;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Integer(v));
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGsE(self, msg);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__number(self, neg) {
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 48)) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
    if (_bind === -1) {
    } else {
      const _Some = _bind;
      const _x = _Some;
      switch (_x) {
        case 120: {
          const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__radix__int(self, 16);
          let _tmp;
          if (_bind$2.$tag === 1) {
            const _ok = _bind$2;
            _tmp = _ok._0;
          } else {
            return _bind$2;
          }
          return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(_tmp);
        }
        case 111: {
          const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__radix__int(self, 8);
          let _tmp$2;
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            _tmp$2 = _ok._0;
          } else {
            return _bind$3;
          }
          return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(_tmp$2);
        }
        case 98: {
          const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__radix__int(self, 2);
          let _tmp$3;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$3 = _ok._0;
          } else {
            return _bind$4;
          }
          return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(_tmp$3);
        }
      }
    }
  }
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser21scan__digits__decimal(self);
  let int_part;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    int_part = _ok._0;
  } else {
    return _bind;
  }
  if (int_part.length > 1 && (0 >>> 0 < int_part.length ? int_part.charCodeAt(0) : $oob()) === 48) {
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "leading zeros are not allowed in integers");
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
  }
  const has_frac = new _M0TPB8MutLocalGbE(false);
  const frac = new _M0TPB8MutLocalGsE("");
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 46)) {
    if (!_M0MP212yuxuan_2dfan8moonmark10TomlParser15peek__digit__at(self, 1)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected a digit after '.'");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    self.pos = self.pos + 1 | 0;
    has_frac.val = true;
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser21scan__digits__decimal(self);
    let _tmp;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _tmp = _ok._0;
    } else {
      return _bind$2;
    }
    frac.val = _tmp;
  }
  const has_exp = new _M0TPB8MutLocalGbE(false);
  const exp = new _M0TPB8MutLocalGsE("");
  const exp_neg = new _M0TPB8MutLocalGbE(false);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 101) || _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 69)) {
    self.pos = self.pos + 1 | 0;
    has_exp.val = true;
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 43)) {
      self.pos = self.pos + 1 | 0;
    } else {
      if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 45)) {
        self.pos = self.pos + 1 | 0;
        exp_neg.val = true;
      }
    }
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser21scan__digits__decimal(self);
    let _tmp;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _tmp = _ok._0;
    } else {
      return _bind$2;
    }
    exp.val = _tmp;
  }
  if (!has_frac.val && !has_exp.val) {
    const text = `${neg ? "-" : ""}${int_part}`;
    let msg;
    _L: {
      let v;
      _L$2: {
        const _bind$2 = _M0FP212yuxuan_2dfan8moonmark21parse__int64__checked(text, 10);
        if (_bind$2.$tag === 1) {
          const _Ok = _bind$2;
          const _v = _Ok._0;
          v = _v;
          break _L$2;
        } else {
          const _Err = _bind$2;
          const _msg = _Err._0;
          msg = _msg;
          break _L;
        }
      }
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Integer(v));
    }
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, msg);
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
  }
  const text = new _M0TPB8MutLocalGsE(`${neg ? "-" : ""}${int_part}`);
  if (has_frac.val) {
    text.val = `${text.val}.${frac.val}`;
  }
  if (has_exp.val) {
    text.val = `${text.val}e${exp_neg.val ? "-" : ""}${exp.val}`;
  }
  let msg;
  _L: {
    let v;
    _L$2: {
      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark22parse__double__checked(text.val);
      if (_bind$2.$tag === 1) {
        const _Ok = _bind$2;
        const _v = _Ok._0;
        v = _v;
        break _L$2;
      } else {
        const _Err = _bind$2;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(v));
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGsE(self, msg);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser27parse__number__or__datetime(self) {
  const neg = new _M0TPB8MutLocalGbE(false);
  const signed = new _M0TPB8MutLocalGbE(false);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 43)) {
    self.pos = self.pos + 1 | 0;
    signed.val = true;
  } else {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 45)) {
      self.pos = self.pos + 1 | 0;
      neg.val = true;
      signed.val = true;
    }
  }
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
  if (_bind === -1) {
  } else {
    const _Some = _bind;
    const _x = _Some;
    switch (_x) {
      case 105: {
        const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "inf");
        if (_bind$2.$tag === 1) {
          const _ok = _bind$2;
          _ok._0;
        } else {
          return _bind$2;
        }
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(neg.val ? -1 / 0 : 1 / 0));
      }
      case 110: {
        const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "nan");
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _ok._0;
        } else {
          return _bind$3;
        }
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(0 / 0));
      }
    }
  }
  if (signed.val) {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__date(self) || _M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__time(self)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "a date or time cannot have a sign");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 48)) {
      _L: {
        _L$2: {
          const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__at(self, 1);
          if (_bind$2 === -1) {
          } else {
            const _Some = _bind$2;
            const _x = _Some;
            switch (_x) {
              case 120: {
                break _L$2;
              }
              case 111: {
                break _L$2;
              }
              case 98: {
                break _L$2;
              }
            }
          }
          break _L;
        }
        const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "hexadecimal, octal and binary integers cannot have a sign");
        if (_bind$2.$tag === 1) {
          const _ok = _bind$2;
          _ok._0;
        } else {
          return _bind$2;
        }
      }
    }
  } else {
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__date(self)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser15parse__datetime(self);
      let _tmp;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _tmp = _ok._0;
      } else {
        return _bind$2;
      }
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(_tmp);
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser17looks__like__time(self)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__local__time(self);
      let _tmp;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _tmp = _ok._0;
      } else {
        return _bind$2;
      }
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(_tmp);
    }
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__number(self, neg.val);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__value(self, value_path) {
  _L: {
    let c;
    _L$2: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4peek(self);
      if (_bind === -1) {
        break _L;
      } else {
        const _Some = _bind;
        const _x = _Some;
        switch (_x) {
          case 34: {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser20parse__basic__string(self, true);
            let _tmp;
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              _tmp = _ok._0;
            } else {
              return _bind$2;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue6String(_tmp));
          }
          case 39: {
            const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser22parse__literal__string(self, true);
            let _tmp$2;
            if (_bind$3.$tag === 1) {
              const _ok = _bind$3;
              _tmp$2 = _ok._0;
            } else {
              return _bind$3;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue6String(_tmp$2));
          }
          case 91: {
            return _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__array(self, value_path);
          }
          case 123: {
            return _M0MP212yuxuan_2dfan8moonmark10TomlParser20parse__inline__table(self, value_path);
          }
          case 116: {
            const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "true");
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _ok._0;
            } else {
              return _bind$4;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Boolean(true));
          }
          case 102: {
            const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "false");
            if (_bind$5.$tag === 1) {
              const _ok = _bind$5;
              _ok._0;
            } else {
              return _bind$5;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Boolean(false));
          }
          case 105: {
            const _bind$6 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "inf");
            if (_bind$6.$tag === 1) {
              const _ok = _bind$6;
              _ok._0;
            } else {
              return _bind$6;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(1 / 0));
          }
          case 110: {
            const _bind$7 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14parse__keyword(self, "nan");
            if (_bind$7.$tag === 1) {
              const _ok = _bind$7;
              _ok._0;
            } else {
              return _bind$7;
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(0 / 0));
          }
          default: {
            if (_x === 43 || (_x === 45 || _M0FP212yuxuan_2dfan8moonmark15is__digit__char(_x))) {
              c = _x;
              break _L$2;
            } else {
              break _L;
            }
          }
        }
      }
    }
    return _M0MP212yuxuan_2dfan8moonmark10TomlParser27parse__number__or__datetime(self);
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGsE(self, "expected a value");
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__array(self, value_path) {
  self.pos = self.pos + 1 | 0;
  const items = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9TomlValueE([], 0);
  const first = new _M0TPB8MutLocalGbE(true);
  while (true) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser15skip__array__ws(self);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated array");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 93)) {
      self.pos = self.pos + 1 | 0;
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array(items));
    }
    if (!first.val) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected ',' in array");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    const elem_path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
    const _bind$2 = value_path.len;
    const _bind$3 = value_path.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const seg = _bind$3[_];
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(elem_path, seg);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const last_idx = _M0MPC15array5Array6lengthGUiiEE(elem_path) - 1 | 0;
    if (last_idx >= 0) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(elem_path, last_idx, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(_M0MPC15array5Array2atGUiiEE(elem_path, last_idx).name, _M0MPC15array5Array6lengthGUiiEE(items)));
    } else {
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(elem_path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg("", _M0MPC15array5Array6lengthGUiiEE(items)));
    }
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__value(self, elem_path);
    let value;
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      value = _ok._0;
    } else {
      return _bind$4;
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(items, value);
    first.val = false;
    const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser15skip__array__ws(self);
    if (_bind$5.$tag === 1) {
      const _ok = _bind$5;
      _ok._0;
    } else {
      return _bind$5;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 44)) {
      self.pos = self.pos + 1 | 0;
      first.val = true;
      continue;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 93)) {
      self.pos = self.pos + 1 | 0;
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array(items));
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const _bind$6 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated array");
      if (_bind$6.$tag === 1) {
        const _ok = _bind$6;
        _ok._0;
      } else {
        return _bind$6;
      }
    }
    const _bind$6 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected ',' or ']' in array");
    if (_bind$6.$tag === 1) {
      const _ok = _bind$6;
      _ok._0;
    } else {
      return _bind$6;
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser20parse__inline__table(self, value_path) {
  self.pos = self.pos + 1 | 0;
  const _bind = [];
  const table = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind, 0, 0), undefined);
  const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self);
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    _ok._0;
  } else {
    return _bind$2;
  }
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 125)) {
    self.pos = self.pos + 1 | 0;
    _M0MPB3Map3setGsbE(self.inline, _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(value_path), true);
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table));
  }
  while (true) {
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__dotted__key(self);
    let parts;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      parts = _ok._0;
    } else {
      return _bind$3;
    }
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self);
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      _ok._0;
    } else {
      return _bind$4;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 61)) {
      self.pos = self.pos + 1 | 0;
    } else {
      const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected '=' in inline table");
      if (_bind$5.$tag === 1) {
        const _ok = _bind$5;
        _ok._0;
      } else {
        return _bind$5;
      }
    }
    const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self);
    if (_bind$5.$tag === 1) {
      const _ok = _bind$5;
      _ok._0;
    } else {
      return _bind$5;
    }
    const nested_path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
    const _bind$6 = value_path.len;
    const _bind$7 = value_path.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$6) {
        const seg = _bind$7[_];
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(nested_path, seg);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$8 = parts.len;
    const _bind$9 = parts.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$8) {
        const part = _bind$9[_];
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(nested_path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(part, -1));
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$10 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__value(self, nested_path);
    let value;
    if (_bind$10.$tag === 1) {
      const _ok = _bind$10;
      value = _ok._0;
    } else {
      return _bind$10;
    }
    const _bind$11 = _M0MP212yuxuan_2dfan8moonmark10TomlParser14assign__dotted(self, table, value_path, parts, value);
    if (_bind$11.$tag === 1) {
      const _ok = _bind$11;
      _ok._0;
    } else {
      return _bind$11;
    }
    const _bind$12 = _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self);
    if (_bind$12.$tag === 1) {
      const _ok = _bind$12;
      _ok._0;
    } else {
      return _bind$12;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 44)) {
      self.pos = self.pos + 1 | 0;
      const _bind$13 = _M0MP212yuxuan_2dfan8moonmark10TomlParser16skip__inline__ws(self);
      if (_bind$13.$tag === 1) {
        const _ok = _bind$13;
        _ok._0;
      } else {
        return _bind$13;
      }
      if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 125)) {
        if (_M0IP212yuxuan_2dfan8moonmark11TomlVersionPB2Eq5equal(self.version, 0)) {
          const _bind$14 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "trailing comma in inline table");
          if (_bind$14.$tag === 1) {
            const _ok = _bind$14;
            _ok._0;
          } else {
            return _bind$14;
          }
        }
        self.pos = self.pos + 1 | 0;
        _M0MPB3Map3setGsbE(self.inline, _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(value_path), true);
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table));
      }
      continue;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 125)) {
      self.pos = self.pos + 1 | 0;
      _M0MPB3Map3setGsbE(self.inline, _M0FP212yuxuan_2dfan8moonmark18toml__path__encode(value_path), true);
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table));
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      const _bind$13 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "unterminated inline table");
      if (_bind$13.$tag === 1) {
        const _ok = _bind$13;
        _ok._0;
      } else {
        return _bind$13;
      }
    }
    const _bind$13 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected ',' or '}' in inline table");
    if (_bind$13.$tag === 1) {
      const _ok = _bind$13;
      _ok._0;
    } else {
      return _bind$13;
    }
    continue;
  }
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__key__value(self, table, base_path) {
  const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser18parse__dotted__key(self);
  let parts;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    parts = _ok._0;
  } else {
    return _bind;
  }
  _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
  if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 61)) {
    self.pos = self.pos + 1 | 0;
  } else {
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "expected '=' after key");
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
  }
  _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
  const value_path = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark11TomlPathSegE([], 0);
  const _bind$2 = base_path.len;
  const _bind$3 = base_path.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(value_path, seg);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = parts.len;
  const _bind$5 = parts.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const part = _bind$5[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(value_path, new _M0TP212yuxuan_2dfan8moonmark11TomlPathSeg(part, -1));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$6 = _M0MP212yuxuan_2dfan8moonmark10TomlParser12parse__value(self, value_path);
  let value;
  if (_bind$6.$tag === 1) {
    const _ok = _bind$6;
    value = _ok._0;
  } else {
    return _bind$6;
  }
  return _M0MP212yuxuan_2dfan8moonmark10TomlParser14assign__dotted(self, table, base_path, parts, value);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser11skip__blank(self) {
  const again = new _M0TPB8MutLocalGbE(true);
  while (true) {
    if (again.val) {
      again.val = false;
      _M0MP212yuxuan_2dfan8moonmark10TomlParser8skip__ws(self);
      if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
        return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
      }
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (c === 10) {
        self.pos = self.pos + 1 | 0;
        again.val = true;
      } else {
        if (c === 35) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser13skip__comment(self);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
          again.val = true;
        } else {
          if (_M0FP212yuxuan_2dfan8moonmark17is__toml__control(c)) {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser4failGuE(self, "control character outside a string");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10TomlParser15parse__document(self) {
  while (true) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser11skip__blank(self);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser3eof(self)) {
      return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
    }
    if (_M0MP212yuxuan_2dfan8moonmark10TomlParser8peek__is(self, 91)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser13parse__header(self);
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    } else {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17parse__key__value(self, self.current, self.current_path);
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10TomlParser17expect__line__end(self);
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
    continue;
  }
}
function _M0FP212yuxuan_2dfan8moonmark20toml__parse__version(input, version) {
  const parser = _M0MP212yuxuan_2dfan8moonmark10TomlParser12new__version(input, version);
  let _try_err;
  _L: {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10TomlParser15parse__document(parser);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE2Ok(parser.root);
  }
  let err;
  _L$2: {
    let msg;
    _L$3: {
      if (_try_err.$tag === 0) {
        const _Failure = _try_err;
        const _msg = _Failure._0;
        msg = _msg;
        break _L$3;
      } else {
        err = _try_err;
        break _L$2;
      }
    }
    return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err(msg);
  }
  return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err(_M0FP15Error10to__string(err));
}
function _M0FP212yuxuan_2dfan8moonmark11toml__parse(input) {
  return _M0FP212yuxuan_2dfan8moonmark20toml__parse__version(input, 0);
}
function _M0FP212yuxuan_2dfan8moonmark15toml__parse__11(input) {
  return _M0FP212yuxuan_2dfan8moonmark20toml__parse__version(input, 1);
}
function _M0FP212yuxuan_2dfan8moonmark20datetime__json__type(s) {
  const chars = _M0MPC16string6String9to__array(s);
  const has_t = new _M0TPB8MutLocalGbE(false);
  const has_colon = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 84) {
        has_t.val = true;
      }
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 58) {
        has_colon.val = true;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (has_t.val) {
    const j = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(chars) - 1 | 0);
    const offset = new _M0TPB8MutLocalGbE(false);
    while (true) {
      if (j.val >= 0) {
        if (_M0MPC15array5Array2atGcE(chars, j.val) === 84) {
          break;
        }
        if (_M0MPC15array5Array2atGcE(chars, j.val) === 90 || (_M0MPC15array5Array2atGcE(chars, j.val) === 43 || _M0MPC15array5Array2atGcE(chars, j.val) === 45)) {
          offset.val = true;
          break;
        }
        j.val = j.val - 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return offset.val ? "datetime" : "datetime-local";
  } else {
    return has_colon.val ? "time-local" : "date-local";
  }
}
function _M0FP212yuxuan_2dfan8moonmark20json__escape__string(s) {
  return _M0MPC14json4Json17stringify_2einner(_M0MPC14json4Json6string(s), false, 0, undefined);
}
function _M0FP212yuxuan_2dfan8moonmark14toml__to__json(value) {
  let table;
  _L: {
    let items;
    _L$2: {
      let s;
      _L$3: {
        let b;
        _L$4: {
          let f;
          _L$5: {
            let i;
            _L$6: {
              let s$2;
              _L$7: {
                switch (value.$tag) {
                  case 0: {
                    const _String = value;
                    const _s = _String._0;
                    s$2 = _s;
                    break _L$7;
                  }
                  case 1: {
                    const _Integer = value;
                    const _i = _Integer._0;
                    i = _i;
                    break _L$6;
                  }
                  case 2: {
                    const _Float = value;
                    const _f = _Float._0;
                    f = _f;
                    break _L$5;
                  }
                  case 3: {
                    const _Boolean = value;
                    const _b = _Boolean._0;
                    b = _b;
                    break _L$4;
                  }
                  case 4: {
                    const _Datetime = value;
                    const _s$2 = _Datetime._0;
                    s = _s$2;
                    break _L$3;
                  }
                  case 5: {
                    const _Array = value;
                    const _items = _Array._0;
                    items = _items;
                    break _L$2;
                  }
                  default: {
                    const _Table = value;
                    const _table = _Table._0;
                    table = _table;
                    break _L;
                  }
                }
              }
              return `{\"type\":\"string\",\"value\":${_M0FP212yuxuan_2dfan8moonmark20json__escape__string(s$2)}}`;
            }
            return `{\"type\":\"integer\",\"value\":\"${_M0MPC15int645Int6418to__string_2einner(i, 10)}\"}`;
          }
          return `{\"type\":\"float\",\"value\":\"${_M0FP212yuxuan_2dfan8moonmark19format__toml__float(f)}\"}`;
        }
        return `{\"type\":\"bool\",\"value\":\"${b ? "true" : "false"}\"}`;
      }
      return `{\"type\":\"${_M0FP212yuxuan_2dfan8moonmark20datetime__json__type(s)}\",\"value\":${_M0FP212yuxuan_2dfan8moonmark20json__escape__string(s)}}`;
    }
    const out = new _M0TPB5ArrayGcE([91], 1);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
        if (i.val > 0) {
          _M0MPC15array5Array4pushGcE(out, 44);
        }
        _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0FP212yuxuan_2dfan8moonmark14toml__to__json(_M0MPC15array5Array2atGUiiEE(items, i.val)));
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC15array5Array4pushGcE(out, 93);
    return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
  }
  return _M0FP212yuxuan_2dfan8moonmark21toml__table__to__json(table);
}
function _M0FP212yuxuan_2dfan8moonmark21toml__table__to__json(table) {
  const keys = new _M0TPB5ArrayGsE([], 0);
  const _it = _M0MPB3Map4keysGssE(table);
  while (true) {
    let k;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _k = _Some;
        k = _k;
        break _L;
      }
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(keys, k);
    continue;
  }
  _M0MPC15array5Array8sort__byGsE(keys, _M0FP212yuxuan_2dfan8moonmark21compare__strings__lex);
  const out = new _M0TPB5ArrayGcE([123], 1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      if (i.val > 0) {
        _M0MPC15array5Array4pushGcE(out, 44);
      }
      _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0FP212yuxuan_2dfan8moonmark20json__escape__string(_M0MPC15array5Array2atGUiiEE(keys, i.val)));
      _M0MPC15array5Array4pushGcE(out, 58);
      let v;
      _L: {
        _L$2: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _v = _Some;
            v = _v;
            break _L$2;
          }
          break _L;
        }
        _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0FP212yuxuan_2dfan8moonmark14toml__to__json(v));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGcE(out, 125);
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
}
function _M0FP212yuxuan_2dfan8moonmark19commonmark__options() {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(false, false, false, false, false, false, false, false, false, false, false, false);
}
function _M0FP212yuxuan_2dfan8moonmark19label__string__into(node, out) {
  let chars;
  _L: {
    _L$2: {
      let chars$2;
      _L$3: {
        let label;
        _L$4: {
          let children;
          _L$5: {
            let chars$3;
            _L$6: {
              let chars$4;
              _L$7: {
                switch (node.$tag) {
                  case 0: {
                    const _Text = node;
                    const _chars = _Text._0;
                    chars$4 = _chars;
                    break _L$7;
                  }
                  case 1: {
                    const _Code = node;
                    const _chars$2 = _Code._0;
                    chars$3 = _chars$2;
                    break _L$6;
                  }
                  case 4: {
                    const _Link = node;
                    const _children = _Link._0;
                    children = _children;
                    break _L$5;
                  }
                  case 5: {
                    const _Image = node;
                    const _children$2 = _Image._0;
                    children = _children$2;
                    break _L$5;
                  }
                  case 2: {
                    const _Emph = node;
                    const _children$3 = _Emph._0;
                    children = _children$3;
                    break _L$5;
                  }
                  case 3: {
                    const _Strong = node;
                    const _children$4 = _Strong._0;
                    children = _children$4;
                    break _L$5;
                  }
                  case 10: {
                    const _Strikethrough = node;
                    const _children$5 = _Strikethrough._0;
                    children = _children$5;
                    break _L$5;
                  }
                  case 12: {
                    const _Subscript = node;
                    const _children$6 = _Subscript._0;
                    children = _children$6;
                    break _L$5;
                  }
                  case 13: {
                    const _Superscript = node;
                    const _children$7 = _Superscript._0;
                    children = _children$7;
                    break _L$5;
                  }
                  case 11: {
                    const _FootnoteRef = node;
                    const _label = _FootnoteRef._0;
                    label = _label;
                    break _L$4;
                  }
                  case 14: {
                    const _MathInline = node;
                    const _chars$3 = _MathInline._0;
                    chars$2 = _chars$3;
                    break _L$3;
                  }
                  case 15: {
                    const _MathDisplay = node;
                    const _chars$4 = _MathDisplay._0;
                    chars$2 = _chars$4;
                    break _L$3;
                  }
                  case 6: {
                    break _L$2;
                  }
                  case 7: {
                    break _L$2;
                  }
                  case 8: {
                    const _Html = node;
                    const _chars$5 = _Html._0;
                    chars = _chars$5;
                    break _L;
                  }
                  default: {
                    return;
                  }
                }
              }
              _M0FP212yuxuan_2dfan8moonmark11push__chars(out, chars$4);
              return;
            }
            _M0FP212yuxuan_2dfan8moonmark11push__chars(out, chars$3);
            return;
          }
          const _bind = children.len;
          const _bind$2 = children.buf;
          let _tmp = 0;
          while (true) {
            const _ = _tmp;
            if (_ < _bind) {
              const child = _bind$2[_];
              _M0FP212yuxuan_2dfan8moonmark19label__string__into(child, out);
              _tmp = _ + 1 | 0;
              continue;
            } else {
              return;
            }
          }
        }
        _M0FP212yuxuan_2dfan8moonmark11push__chars(out, _M0MPC16string6String9to__array(label));
        return;
      }
      _M0FP212yuxuan_2dfan8moonmark11push__chars(out, chars$2);
      return;
    }
    _M0MPC15array5Array4pushGcE(out, 10);
    return;
  }
  _M0FP212yuxuan_2dfan8moonmark11push__chars(out, chars);
}
function _M0FP212yuxuan_2dfan8moonmark13label__string(nodes, start_idx) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const k = new _M0TPB8MutLocalGiE(start_idx);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(nodes)) {
      _M0FP212yuxuan_2dfan8moonmark19label__string__into(_M0MPC15array5Array2atGUiiEE(nodes, k.val), out);
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes) {
  const chars = _M0FP212yuxuan_2dfan8moonmark13label__string(nodes, 0);
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 10) {
        _M0MPC15array5Array4pushGcE(out, 32);
      } else {
        _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(chars, i.val));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(out));
}
function _M0FP212yuxuan_2dfan8moonmark16after__tag__name(rest, name_len) {
  if (_M0MPC15array5Array6lengthGcE(rest) === name_len) {
    return true;
  } else {
    const c = _M0MPC15array5Array2atGcE(rest, name_len);
    return c === 32 || (c === 9 || c === 62);
  }
}
function _M0FP212yuxuan_2dfan8moonmark20is__block__tag__name(name) {
  const lower = _M0FP212yuxuan_2dfan8moonmark12ascii__lower(name);
  const s = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(lower);
  switch (s) {
    case "address": {
      return true;
    }
    case "article": {
      return true;
    }
    case "aside": {
      return true;
    }
    case "base": {
      return true;
    }
    case "basefont": {
      return true;
    }
    case "blockquote": {
      return true;
    }
    case "body": {
      return true;
    }
    case "caption": {
      return true;
    }
    case "center": {
      return true;
    }
    case "col": {
      return true;
    }
    case "colgroup": {
      return true;
    }
    case "dd": {
      return true;
    }
    case "details": {
      return true;
    }
    case "dialog": {
      return true;
    }
    case "dir": {
      return true;
    }
    case "div": {
      return true;
    }
    case "dl": {
      return true;
    }
    case "dt": {
      return true;
    }
    case "fieldset": {
      return true;
    }
    case "figcaption": {
      return true;
    }
    case "figure": {
      return true;
    }
    case "footer": {
      return true;
    }
    case "form": {
      return true;
    }
    case "frame": {
      return true;
    }
    case "frameset": {
      return true;
    }
    case "h1": {
      return true;
    }
    case "h2": {
      return true;
    }
    case "h3": {
      return true;
    }
    case "h4": {
      return true;
    }
    case "h5": {
      return true;
    }
    case "h6": {
      return true;
    }
    case "head": {
      return true;
    }
    case "header": {
      return true;
    }
    case "hr": {
      return true;
    }
    case "html": {
      return true;
    }
    case "iframe": {
      return true;
    }
    case "legend": {
      return true;
    }
    case "li": {
      return true;
    }
    case "link": {
      return true;
    }
    case "main": {
      return true;
    }
    case "menu": {
      return true;
    }
    case "menuitem": {
      return true;
    }
    case "nav": {
      return true;
    }
    case "noframes": {
      return true;
    }
    case "ol": {
      return true;
    }
    case "optgroup": {
      return true;
    }
    case "option": {
      return true;
    }
    case "p": {
      return true;
    }
    case "param": {
      return true;
    }
    case "search": {
      return true;
    }
    case "section": {
      return true;
    }
    case "summary": {
      return true;
    }
    case "table": {
      return true;
    }
    case "tbody": {
      return true;
    }
    case "td": {
      return true;
    }
    case "tfoot": {
      return true;
    }
    case "th": {
      return true;
    }
    case "thead": {
      return true;
    }
    case "title": {
      return true;
    }
    case "tr": {
      return true;
    }
    case "track": {
      return true;
    }
    case "ul": {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark18parse__html__cdata(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const prefix = _M0MPC16string6String9to__array("<![CDATA[");
  if ((pos + _M0MPC15array5Array6lengthGcE(prefix) | 0) > len) {
    return undefined;
  }
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(prefix)) {
      if (_M0MPC15array5Array2atGcE(chars, pos + k.val | 0) !== _M0MPC15array5Array2atGcE(prefix, k.val)) {
        return undefined;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const i = new _M0TPB8MutLocalGiE(pos + _M0MPC15array5Array6lengthGcE(prefix) | 0);
  while (true) {
    if ((i.val + 3 | 0) <= len) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 93 && (_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 93 && _M0MPC15array5Array2atGcE(chars, i.val + 2 | 0) === 62)) {
        return i.val + 3 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark20parse__html__comment(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if ((pos + 4 | 0) > len || (_M0MPC15array5Array2atGcE(chars, pos) !== 60 || (_M0MPC15array5Array2atGcE(chars, pos + 1 | 0) !== 33 || (_M0MPC15array5Array2atGcE(chars, pos + 2 | 0) !== 45 || _M0MPC15array5Array2atGcE(chars, pos + 3 | 0) !== 45)))) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(pos + 4 | 0);
  while (true) {
    if ((i.val + 3 | 0) <= len) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 45 && (_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 45 && _M0MPC15array5Array2atGcE(chars, i.val + 2 | 0) === 62)) {
        return i.val + 3 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark24parse__html__declaration(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if ((pos + 3 | 0) > len || (_M0MPC15array5Array2atGcE(chars, pos) !== 60 || (_M0MPC15array5Array2atGcE(chars, pos + 1 | 0) !== 33 || !_M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, pos + 2 | 0))))) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(pos + 3 | 0);
  while (true) {
    if (i.val < len) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 62) {
        return i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark15parse__html__pi(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if ((pos + 2 | 0) > len || (_M0MPC15array5Array2atGcE(chars, pos) !== 60 || _M0MPC15array5Array2atGcE(chars, pos + 1 | 0) !== 63)) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(pos + 2 | 0);
  while (true) {
    if ((i.val + 1 | 0) < len) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 63 && _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 62) {
        return i.val + 2 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16parse__html__tag(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if (pos >= len || _M0MPC15array5Array2atGcE(chars, pos) !== 60) {
    return undefined;
  }
  if ((pos + 1 | 0) < len && _M0MPC15array5Array2atGcE(chars, pos + 1 | 0) === 33) {
    if ((pos + 3 | 0) < len && (_M0MPC15array5Array2atGcE(chars, pos + 2 | 0) === 45 && _M0MPC15array5Array2atGcE(chars, pos + 3 | 0) === 45)) {
      if ((pos + 4 | 0) < len && _M0MPC15array5Array2atGcE(chars, pos + 4 | 0) === 62) {
        return pos + 5 | 0;
      }
      if ((pos + 5 | 0) < len && (_M0MPC15array5Array2atGcE(chars, pos + 4 | 0) === 45 && _M0MPC15array5Array2atGcE(chars, pos + 5 | 0) === 62)) {
        return pos + 6 | 0;
      }
      return _M0FP212yuxuan_2dfan8moonmark20parse__html__comment(chars, pos);
    }
    if ((pos + 8 | 0) < len && _M0MPC15array5Array2atGcE(chars, pos + 2 | 0) === 91) {
      return _M0FP212yuxuan_2dfan8moonmark18parse__html__cdata(chars, pos);
    }
    return _M0FP212yuxuan_2dfan8moonmark24parse__html__declaration(chars, pos);
  }
  if ((pos + 1 | 0) < len && _M0MPC15array5Array2atGcE(chars, pos + 1 | 0) === 63) {
    return _M0FP212yuxuan_2dfan8moonmark15parse__html__pi(chars, pos);
  }
  const i = new _M0TPB8MutLocalGiE(pos + 1 | 0);
  let is_close;
  if (i.val < len && _M0MPC15array5Array2atGcE(chars, i.val) === 47) {
    i.val = i.val + 1 | 0;
    is_close = true;
  } else {
    is_close = false;
  }
  if (i.val >= len || !_M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, i.val))) {
    return undefined;
  }
  i.val = i.val + 1 | 0;
  while (true) {
    if (i.val < len && (_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(chars, i.val)) || _M0MPC15array5Array2atGcE(chars, i.val) === 45)) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (is_close) {
    while (true) {
      if (i.val < len && (_M0MPC15array5Array2atGcE(chars, i.val) === 32 || (_M0MPC15array5Array2atGcE(chars, i.val) === 9 || _M0MPC15array5Array2atGcE(chars, i.val) === 10))) {
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (i.val < len && _M0MPC15array5Array2atGcE(chars, i.val) === 62) {
      return i.val + 1 | 0;
    }
    return undefined;
  }
  while (true) {
    const ws = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < len && (_M0MPC15array5Array2atGcE(chars, i.val) === 32 || (_M0MPC15array5Array2atGcE(chars, i.val) === 9 || _M0MPC15array5Array2atGcE(chars, i.val) === 10))) {
        ws.val = ws.val + 1 | 0;
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (i.val >= len) {
      return undefined;
    }
    if (_M0MPC15array5Array2atGcE(chars, i.val) === 62) {
      return i.val + 1 | 0;
    }
    if (_M0MPC15array5Array2atGcE(chars, i.val) === 47) {
      if ((i.val + 1 | 0) < len && _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 62) {
        return i.val + 2 | 0;
      }
      return undefined;
    }
    if (ws.val === 0) {
      return undefined;
    }
    if (!(_M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, i.val)) || (_M0MPC15array5Array2atGcE(chars, i.val) === 95 || _M0MPC15array5Array2atGcE(chars, i.val) === 58))) {
      return undefined;
    }
    i.val = i.val + 1 | 0;
    while (true) {
      if (i.val < len && (_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(chars, i.val)) || (_M0MPC15array5Array2atGcE(chars, i.val) === 95 || (_M0MPC15array5Array2atGcE(chars, i.val) === 46 || (_M0MPC15array5Array2atGcE(chars, i.val) === 58 || _M0MPC15array5Array2atGcE(chars, i.val) === 45))))) {
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const after_name = i.val;
    while (true) {
      if (i.val < len && (_M0MPC15array5Array2atGcE(chars, i.val) === 32 || (_M0MPC15array5Array2atGcE(chars, i.val) === 9 || _M0MPC15array5Array2atGcE(chars, i.val) === 10))) {
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (i.val < len && _M0MPC15array5Array2atGcE(chars, i.val) === 61) {
      i.val = i.val + 1 | 0;
      while (true) {
        if (i.val < len && (_M0MPC15array5Array2atGcE(chars, i.val) === 32 || (_M0MPC15array5Array2atGcE(chars, i.val) === 9 || _M0MPC15array5Array2atGcE(chars, i.val) === 10))) {
          i.val = i.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (i.val >= len) {
        return undefined;
      }
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 34 || _M0MPC15array5Array2atGcE(chars, i.val) === 39) {
        const quote = _M0MPC15array5Array2atGcE(chars, i.val);
        i.val = i.val + 1 | 0;
        while (true) {
          if (i.val < len && _M0MPC15array5Array2atGcE(chars, i.val) !== quote) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (i.val >= len) {
          return undefined;
        }
        i.val = i.val + 1 | 0;
      } else {
        const saw = new _M0TPB8MutLocalGbE(false);
        while (true) {
          if (i.val < len && (_M0MPC15array5Array2atGcE(chars, i.val) !== 32 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 9 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 10 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 34 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 39 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 61 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 60 && (_M0MPC15array5Array2atGcE(chars, i.val) !== 62 && _M0MPC15array5Array2atGcE(chars, i.val) !== 96))))))))) {
            saw.val = true;
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (!saw.val) {
          return undefined;
        }
      }
    } else {
      i.val = after_name;
    }
    continue;
  }
}
function _M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent) {
  if (indent > 3 || (indent >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, indent) !== 60)) {
    return 0;
  }
  const rest = _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, indent, _M0MPC15array5Array6lengthGcE(line));
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<script") && _M0FP212yuxuan_2dfan8moonmark16after__tag__name(rest, 7)) {
    return 1;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<pre") && _M0FP212yuxuan_2dfan8moonmark16after__tag__name(rest, 4)) {
    return 1;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<style") && _M0FP212yuxuan_2dfan8moonmark16after__tag__name(rest, 6)) {
    return 1;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<textarea") && _M0FP212yuxuan_2dfan8moonmark16after__tag__name(rest, 9)) {
    return 1;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<!--")) {
    return 2;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<?")) {
    return 3;
  }
  if (_M0MPC15array5Array6lengthGcE(rest) >= 3 && (_M0MPC15array5Array2atGcE(rest, 0) === 60 && (_M0MPC15array5Array2atGcE(rest, 1) === 33 && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(rest, 2))))) {
    return 4;
  }
  if (_M0FP212yuxuan_2dfan8moonmark26starts__with__ignore__case(rest, "<![CDATA[")) {
    return 5;
  }
  const k = new _M0TPB8MutLocalGiE(1);
  if (k.val < _M0MPC15array5Array6lengthGcE(rest) && _M0MPC15array5Array2atGcE(rest, k.val) === 47) {
    k.val = k.val + 1 | 0;
  }
  if (k.val < _M0MPC15array5Array6lengthGcE(rest) && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(rest, k.val))) {
    const name = new _M0TPB5ArrayGcE([], 0);
    while (true) {
      if (k.val < _M0MPC15array5Array6lengthGcE(rest) && (_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(rest, k.val)) || _M0MPC15array5Array2atGcE(rest, k.val) === 45)) {
        _M0MPC15array5Array4pushGcE(name, _M0MPC15array5Array2atGcE(rest, k.val));
        k.val = k.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (_M0FP212yuxuan_2dfan8moonmark20is__block__tag__name(name) && (k.val < _M0MPC15array5Array6lengthGcE(rest) && (_M0MPC15array5Array2atGcE(rest, k.val) === 32 || (_M0MPC15array5Array2atGcE(rest, k.val) === 9 || (_M0MPC15array5Array2atGcE(rest, k.val) === 62 || _M0MPC15array5Array2atGcE(rest, k.val) === 47))))) {
      return 6;
    }
    if (_M0FP212yuxuan_2dfan8moonmark20is__block__tag__name(name) && k.val === _M0MPC15array5Array6lengthGcE(rest)) {
      return 6;
    }
  }
  let tag_end;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark16parse__html__tag(rest, 0);
    if (_bind === undefined) {
      return 0;
    } else {
      const _Some = _bind;
      const _tag_end = _Some;
      tag_end = _tag_end;
      break _L;
    }
  }
  const only_spaces = new _M0TPB8MutLocalGbE(true);
  const m = new _M0TPB8MutLocalGiE(tag_end);
  while (true) {
    if (m.val < _M0MPC15array5Array6lengthGcE(rest)) {
      if (_M0MPC15array5Array2atGcE(rest, m.val) !== 32 && _M0MPC15array5Array2atGcE(rest, m.val) !== 9) {
        only_spaces.val = false;
      }
      m.val = m.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return only_spaces.val ? 7 : 0;
}
function _M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent) {
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return false;
  }
  const c = _M0MPC15array5Array2atGcE(line, indent);
  if (c !== 45 && (c !== 42 && c !== 95)) {
    return false;
  }
  const count = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(indent);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) === c) {
        count.val = count.val + 1 | 0;
      } else {
        if (_M0MPC15array5Array2atGcE(line, i.val) !== 32 && _M0MPC15array5Array2atGcE(line, i.val) !== 9) {
          return false;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return count.val >= 3;
}
function _M0FP212yuxuan_2dfan8moonmark16is__blank__after(line, pos) {
  const i = new _M0TPB8MutLocalGiE(pos);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) !== 32 && _M0MPC15array5Array2atGcE(line, i.val) !== 9) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark15advance__1__col(line, off, col) {
  if (off >= _M0MPC15array5Array6lengthGcE(line)) {
    return { _0: off, _1: col };
  }
  if (_M0MPC15array5Array2atGcE(line, off) === 9) {
    if (4 === 0) {
      $panic();
    }
    const chars_to_tab = 4 - (col % 4 | 0) | 0;
    return chars_to_tab > 1 ? { _0: off, _1: col + 1 | 0 } : { _0: off + 1 | 0, _1: col + 1 | 0 };
  } else {
    return { _0: off + 1 | 0, _1: col + 1 | 0 };
  }
}
function _M0FP212yuxuan_2dfan8moonmark21list__content__offset(line, after, marker_len, indent) {
  if (after >= _M0MPC15array5Array6lengthGcE(line)) {
    return { _0: marker_len + 1 | 0, _1: after, _2: indent + marker_len | 0 };
  }
  const spaces_start_col = indent + marker_len | 0;
  const spaces_start_off = after;
  const off = new _M0TPB8MutLocalGiE(after);
  const col = new _M0TPB8MutLocalGiE(spaces_start_col);
  while (true) {
    const res = _M0FP212yuxuan_2dfan8moonmark15advance__1__col(line, off.val, col.val);
    off.val = res._0;
    col.val = res._1;
    const is_ws = off.val < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, off.val) === 32 || _M0MPC15array5Array2atGcE(line, off.val) === 9);
    if (!((col.val - spaces_start_col | 0) < 5 && is_ws)) {
      break;
    }
    continue;
  }
  const blank_item = off.val >= _M0MPC15array5Array6lengthGcE(line);
  const spaces_after = col.val - spaces_start_col | 0;
  if (spaces_after >= 5 || (spaces_after < 1 || blank_item)) {
    const res = _M0FP212yuxuan_2dfan8moonmark15advance__1__col(line, spaces_start_off, spaces_start_col);
    return { _0: marker_len + 1 | 0, _1: res._0, _2: res._1 };
  } else {
    return { _0: marker_len + spaces_after | 0, _1: off.val, _2: col.val };
  }
}
function _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, in_paragraph) {
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return undefined;
  }
  const c = _M0MPC15array5Array2atGcE(line, indent);
  if (c === 45 || (c === 43 || c === 42)) {
    const after = indent + 1 | 0;
    if (after < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, after) !== 32 && _M0MPC15array5Array2atGcE(line, after) !== 9)) {
      return undefined;
    }
    if (in_paragraph && _M0FP212yuxuan_2dfan8moonmark16is__blank__after(line, after)) {
      return undefined;
    }
    let coff;
    let pad;
    let ccol;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark21list__content__offset(line, after, 1, indent);
      const _pad = _bind._0;
      const _coff = _bind._1;
      const _ccol = _bind._2;
      coff = _coff;
      pad = _pad;
      ccol = _ccol;
      break _L;
    }
    return new _M0TP212yuxuan_2dfan8moonmark10ListMarker(false, c, 0, 0, pad, coff, ccol);
  }
  if (_M0FP212yuxuan_2dfan8moonmark9is__digit(c)) {
    const n = new _M0TPB8MutLocalGiE(0);
    const num = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if ((indent + n.val | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0FP212yuxuan_2dfan8moonmark9is__digit(_M0MPC15array5Array2atGcE(line, indent + n.val | 0))) {
        if (n.val >= 9) {
          return undefined;
        }
        num.val = (Math.imul(num.val, 10) | 0) + (_M0MPC15array5Array2atGcE(line, indent + n.val | 0) - 48 | 0) | 0;
        n.val = n.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const after_digits = indent + n.val | 0;
    if (after_digits >= _M0MPC15array5Array6lengthGcE(line)) {
      return undefined;
    }
    const d = _M0MPC15array5Array2atGcE(line, after_digits);
    if (d !== 46 && d !== 41) {
      return undefined;
    }
    const after = after_digits + 1 | 0;
    if (after < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, after) !== 32 && _M0MPC15array5Array2atGcE(line, after) !== 9)) {
      return undefined;
    }
    if (in_paragraph && _M0FP212yuxuan_2dfan8moonmark16is__blank__after(line, after)) {
      return undefined;
    }
    let coff;
    let pad;
    let ccol;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark21list__content__offset(line, after, n.val + 1 | 0, indent);
      const _pad = _bind._0;
      const _coff = _bind._1;
      const _ccol = _bind._2;
      coff = _coff;
      pad = _pad;
      ccol = _ccol;
      break _L;
    }
    return new _M0TP212yuxuan_2dfan8moonmark10ListMarker(true, 0, num.val, d, pad, coff, ccol);
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent) {
  if (indent > 3 || (indent >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, indent) !== 35)) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((indent + n.val | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent + n.val | 0) === 35) {
      n.val = n.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n.val > 6) {
    return undefined;
  }
  const after = indent + n.val | 0;
  if (after < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, after) !== 32 && _M0MPC15array5Array2atGcE(line, after) !== 9)) {
    return undefined;
  }
  const content = new _M0TPB8MutLocalGRPB5ArrayGcEE(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, after, _M0MPC15array5Array6lengthGcE(line))));
  const e = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(content.val));
  while (true) {
    if (e.val > 0 && _M0MPC15array5Array2atGcE(content.val, e.val - 1 | 0) === 35) {
      e.val = e.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (e.val < _M0MPC15array5Array6lengthGcE(content.val) && (e.val === 0 || (_M0MPC15array5Array2atGcE(content.val, e.val - 1 | 0) === 32 || _M0MPC15array5Array2atGcE(content.val, e.val - 1 | 0) === 9))) {
    content.val = _M0FP212yuxuan_2dfan8moonmark16trim__end__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(content.val, 0, e.val));
  }
  return { _0: n.val, _1: content.val };
}
function _M0FP212yuxuan_2dfan8moonmark15entity__entries() {
  return new _M0TPB5ArrayGUssEE([{ _0: "AElig", _1: "Æ" }, { _0: "AMP", _1: "&" }, { _0: "Aacute", _1: "Á" }, { _0: "Abreve", _1: "Ă" }, { _0: "Acirc", _1: "Â" }, { _0: "Acy", _1: "А" }, { _0: "Afr", _1: "𝔄" }, { _0: "Agrave", _1: "À" }, { _0: "Alpha", _1: "Α" }, { _0: "Amacr", _1: "Ā" }, { _0: "And", _1: "⩓" }, { _0: "Aogon", _1: "Ą" }, { _0: "Aopf", _1: "𝔸" }, { _0: "ApplyFunction", _1: "⁡" }, { _0: "Aring", _1: "Å" }, { _0: "Ascr", _1: "𝒜" }, { _0: "Assign", _1: "≔" }, { _0: "Atilde", _1: "Ã" }, { _0: "Auml", _1: "Ä" }, { _0: "Backslash", _1: "∖" }, { _0: "Barv", _1: "⫧" }, { _0: "Barwed", _1: "⌆" }, { _0: "Bcy", _1: "Б" }, { _0: "Because", _1: "∵" }, { _0: "Bernoullis", _1: "ℬ" }, { _0: "Beta", _1: "Β" }, { _0: "Bfr", _1: "𝔅" }, { _0: "Bopf", _1: "𝔹" }, { _0: "Breve", _1: "˘" }, { _0: "Bscr", _1: "ℬ" }, { _0: "Bumpeq", _1: "≎" }, { _0: "CHcy", _1: "Ч" }, { _0: "COPY", _1: "©" }, { _0: "Cacute", _1: "Ć" }, { _0: "Cap", _1: "⋒" }, { _0: "CapitalDifferentialD", _1: "ⅅ" }, { _0: "Cayleys", _1: "ℭ" }, { _0: "Ccaron", _1: "Č" }, { _0: "Ccedil", _1: "Ç" }, { _0: "Ccirc", _1: "Ĉ" }, { _0: "Cconint", _1: "∰" }, { _0: "Cdot", _1: "Ċ" }, { _0: "Cedilla", _1: "¸" }, { _0: "CenterDot", _1: "·" }, { _0: "Cfr", _1: "ℭ" }, { _0: "Chi", _1: "Χ" }, { _0: "CircleDot", _1: "⊙" }, { _0: "CircleMinus", _1: "⊖" }, { _0: "CirclePlus", _1: "⊕" }, { _0: "CircleTimes", _1: "⊗" }, { _0: "ClockwiseContourIntegral", _1: "∲" }, { _0: "CloseCurlyDoubleQuote", _1: "”" }, { _0: "CloseCurlyQuote", _1: "’" }, { _0: "Colon", _1: "∷" }, { _0: "Colone", _1: "⩴" }, { _0: "Congruent", _1: "≡" }, { _0: "Conint", _1: "∯" }, { _0: "ContourIntegral", _1: "∮" }, { _0: "Copf", _1: "ℂ" }, { _0: "Coproduct", _1: "∐" }, { _0: "CounterClockwiseContourIntegral", _1: "∳" }, { _0: "Cross", _1: "⨯" }, { _0: "Cscr", _1: "𝒞" }, { _0: "Cup", _1: "⋓" }, { _0: "CupCap", _1: "≍" }, { _0: "DD", _1: "ⅅ" }, { _0: "DDotrahd", _1: "⤑" }, { _0: "DJcy", _1: "Ђ" }, { _0: "DScy", _1: "Ѕ" }, { _0: "DZcy", _1: "Џ" }, { _0: "Dagger", _1: "‡" }, { _0: "Darr", _1: "↡" }, { _0: "Dashv", _1: "⫤" }, { _0: "Dcaron", _1: "Ď" }, { _0: "Dcy", _1: "Д" }, { _0: "Del", _1: "∇" }, { _0: "Delta", _1: "Δ" }, { _0: "Dfr", _1: "𝔇" }, { _0: "DiacriticalAcute", _1: "´" }, { _0: "DiacriticalDot", _1: "˙" }, { _0: "DiacriticalDoubleAcute", _1: "˝" }, { _0: "DiacriticalGrave", _1: "`" }, { _0: "DiacriticalTilde", _1: "˜" }, { _0: "Diamond", _1: "⋄" }, { _0: "DifferentialD", _1: "ⅆ" }, { _0: "Dopf", _1: "𝔻" }, { _0: "Dot", _1: "¨" }, { _0: "DotDot", _1: "⃜" }, { _0: "DotEqual", _1: "≐" }, { _0: "DoubleContourIntegral", _1: "∯" }, { _0: "DoubleDot", _1: "¨" }, { _0: "DoubleDownArrow", _1: "⇓" }, { _0: "DoubleLeftArrow", _1: "⇐" }, { _0: "DoubleLeftRightArrow", _1: "⇔" }, { _0: "DoubleLeftTee", _1: "⫤" }, { _0: "DoubleLongLeftArrow", _1: "⟸" }, { _0: "DoubleLongLeftRightArrow", _1: "⟺" }, { _0: "DoubleLongRightArrow", _1: "⟹" }, { _0: "DoubleRightArrow", _1: "⇒" }, { _0: "DoubleRightTee", _1: "⊨" }, { _0: "DoubleUpArrow", _1: "⇑" }, { _0: "DoubleUpDownArrow", _1: "⇕" }, { _0: "DoubleVerticalBar", _1: "∥" }, { _0: "DownArrow", _1: "↓" }, { _0: "DownArrowBar", _1: "⤓" }, { _0: "DownArrowUpArrow", _1: "⇵" }, { _0: "DownBreve", _1: "̑" }, { _0: "DownLeftRightVector", _1: "⥐" }, { _0: "DownLeftTeeVector", _1: "⥞" }, { _0: "DownLeftVector", _1: "↽" }, { _0: "DownLeftVectorBar", _1: "⥖" }, { _0: "DownRightTeeVector", _1: "⥟" }, { _0: "DownRightVector", _1: "⇁" }, { _0: "DownRightVectorBar", _1: "⥗" }, { _0: "DownTee", _1: "⊤" }, { _0: "DownTeeArrow", _1: "↧" }, { _0: "Downarrow", _1: "⇓" }, { _0: "Dscr", _1: "𝒟" }, { _0: "Dstrok", _1: "Đ" }, { _0: "ENG", _1: "Ŋ" }, { _0: "ETH", _1: "Ð" }, { _0: "Eacute", _1: "É" }, { _0: "Ecaron", _1: "Ě" }, { _0: "Ecirc", _1: "Ê" }, { _0: "Ecy", _1: "Э" }, { _0: "Edot", _1: "Ė" }, { _0: "Efr", _1: "𝔈" }, { _0: "Egrave", _1: "È" }, { _0: "Element", _1: "∈" }, { _0: "Emacr", _1: "Ē" }, { _0: "EmptySmallSquare", _1: "◻" }, { _0: "EmptyVerySmallSquare", _1: "▫" }, { _0: "Eogon", _1: "Ę" }, { _0: "Eopf", _1: "𝔼" }, { _0: "Epsilon", _1: "Ε" }, { _0: "Equal", _1: "⩵" }, { _0: "EqualTilde", _1: "≂" }, { _0: "Equilibrium", _1: "⇌" }, { _0: "Escr", _1: "ℰ" }, { _0: "Esim", _1: "⩳" }, { _0: "Eta", _1: "Η" }, { _0: "Euml", _1: "Ë" }, { _0: "Exists", _1: "∃" }, { _0: "ExponentialE", _1: "ⅇ" }, { _0: "Fcy", _1: "Ф" }, { _0: "Ffr", _1: "𝔉" }, { _0: "FilledSmallSquare", _1: "◼" }, { _0: "FilledVerySmallSquare", _1: "▪" }, { _0: "Fopf", _1: "𝔽" }, { _0: "ForAll", _1: "∀" }, { _0: "Fouriertrf", _1: "ℱ" }, { _0: "Fscr", _1: "ℱ" }, { _0: "GJcy", _1: "Ѓ" }, { _0: "GT", _1: ">" }, { _0: "Gamma", _1: "Γ" }, { _0: "Gammad", _1: "Ϝ" }, { _0: "Gbreve", _1: "Ğ" }, { _0: "Gcedil", _1: "Ģ" }, { _0: "Gcirc", _1: "Ĝ" }, { _0: "Gcy", _1: "Г" }, { _0: "Gdot", _1: "Ġ" }, { _0: "Gfr", _1: "𝔊" }, { _0: "Gg", _1: "⋙" }, { _0: "Gopf", _1: "𝔾" }, { _0: "GreaterEqual", _1: "≥" }, { _0: "GreaterEqualLess", _1: "⋛" }, { _0: "GreaterFullEqual", _1: "≧" }, { _0: "GreaterGreater", _1: "⪢" }, { _0: "GreaterLess", _1: "≷" }, { _0: "GreaterSlantEqual", _1: "⩾" }, { _0: "GreaterTilde", _1: "≳" }, { _0: "Gscr", _1: "𝒢" }, { _0: "Gt", _1: "≫" }, { _0: "HARDcy", _1: "Ъ" }, { _0: "Hacek", _1: "ˇ" }, { _0: "Hat", _1: "^" }, { _0: "Hcirc", _1: "Ĥ" }, { _0: "Hfr", _1: "ℌ" }, { _0: "HilbertSpace", _1: "ℋ" }, { _0: "Hopf", _1: "ℍ" }, { _0: "HorizontalLine", _1: "─" }, { _0: "Hscr", _1: "ℋ" }, { _0: "Hstrok", _1: "Ħ" }, { _0: "HumpDownHump", _1: "≎" }, { _0: "HumpEqual", _1: "≏" }, { _0: "IEcy", _1: "Е" }, { _0: "IJlig", _1: "Ĳ" }, { _0: "IOcy", _1: "Ё" }, { _0: "Iacute", _1: "Í" }, { _0: "Icirc", _1: "Î" }, { _0: "Icy", _1: "И" }, { _0: "Idot", _1: "İ" }, { _0: "Ifr", _1: "ℑ" }, { _0: "Igrave", _1: "Ì" }, { _0: "Im", _1: "ℑ" }, { _0: "Imacr", _1: "Ī" }, { _0: "ImaginaryI", _1: "ⅈ" }, { _0: "Implies", _1: "⇒" }, { _0: "Int", _1: "∬" }, { _0: "Integral", _1: "∫" }, { _0: "Intersection", _1: "⋂" }, { _0: "InvisibleComma", _1: "⁣" }, { _0: "InvisibleTimes", _1: "⁢" }, { _0: "Iogon", _1: "Į" }, { _0: "Iopf", _1: "𝕀" }, { _0: "Iota", _1: "Ι" }, { _0: "Iscr", _1: "ℐ" }, { _0: "Itilde", _1: "Ĩ" }, { _0: "Iukcy", _1: "І" }, { _0: "Iuml", _1: "Ï" }, { _0: "Jcirc", _1: "Ĵ" }, { _0: "Jcy", _1: "Й" }, { _0: "Jfr", _1: "𝔍" }, { _0: "Jopf", _1: "𝕁" }, { _0: "Jscr", _1: "𝒥" }, { _0: "Jsercy", _1: "Ј" }, { _0: "Jukcy", _1: "Є" }, { _0: "KHcy", _1: "Х" }, { _0: "KJcy", _1: "Ќ" }, { _0: "Kappa", _1: "Κ" }, { _0: "Kcedil", _1: "Ķ" }, { _0: "Kcy", _1: "К" }, { _0: "Kfr", _1: "𝔎" }, { _0: "Kopf", _1: "𝕂" }, { _0: "Kscr", _1: "𝒦" }, { _0: "LJcy", _1: "Љ" }, { _0: "LT", _1: "<" }, { _0: "Lacute", _1: "Ĺ" }, { _0: "Lambda", _1: "Λ" }, { _0: "Lang", _1: "⟪" }, { _0: "Laplacetrf", _1: "ℒ" }, { _0: "Larr", _1: "↞" }, { _0: "Lcaron", _1: "Ľ" }, { _0: "Lcedil", _1: "Ļ" }, { _0: "Lcy", _1: "Л" }, { _0: "LeftAngleBracket", _1: "⟨" }, { _0: "LeftArrow", _1: "←" }, { _0: "LeftArrowBar", _1: "⇤" }, { _0: "LeftArrowRightArrow", _1: "⇆" }, { _0: "LeftCeiling", _1: "⌈" }, { _0: "LeftDoubleBracket", _1: "⟦" }, { _0: "LeftDownTeeVector", _1: "⥡" }, { _0: "LeftDownVector", _1: "⇃" }, { _0: "LeftDownVectorBar", _1: "⥙" }, { _0: "LeftFloor", _1: "⌊" }, { _0: "LeftRightArrow", _1: "↔" }, { _0: "LeftRightVector", _1: "⥎" }, { _0: "LeftTee", _1: "⊣" }, { _0: "LeftTeeArrow", _1: "↤" }, { _0: "LeftTeeVector", _1: "⥚" }, { _0: "LeftTriangle", _1: "⊲" }, { _0: "LeftTriangleBar", _1: "⧏" }, { _0: "LeftTriangleEqual", _1: "⊴" }, { _0: "LeftUpDownVector", _1: "⥑" }, { _0: "LeftUpTeeVector", _1: "⥠" }, { _0: "LeftUpVector", _1: "↿" }, { _0: "LeftUpVectorBar", _1: "⥘" }, { _0: "LeftVector", _1: "↼" }, { _0: "LeftVectorBar", _1: "⥒" }, { _0: "Leftarrow", _1: "⇐" }, { _0: "Leftrightarrow", _1: "⇔" }, { _0: "LessEqualGreater", _1: "⋚" }, { _0: "LessFullEqual", _1: "≦" }, { _0: "LessGreater", _1: "≶" }, { _0: "LessLess", _1: "⪡" }, { _0: "LessSlantEqual", _1: "⩽" }, { _0: "LessTilde", _1: "≲" }, { _0: "Lfr", _1: "𝔏" }, { _0: "Ll", _1: "⋘" }, { _0: "Lleftarrow", _1: "⇚" }, { _0: "Lmidot", _1: "Ŀ" }, { _0: "LongLeftArrow", _1: "⟵" }, { _0: "LongLeftRightArrow", _1: "⟷" }, { _0: "LongRightArrow", _1: "⟶" }, { _0: "Longleftarrow", _1: "⟸" }, { _0: "Longleftrightarrow", _1: "⟺" }, { _0: "Longrightarrow", _1: "⟹" }, { _0: "Lopf", _1: "𝕃" }, { _0: "LowerLeftArrow", _1: "↙" }, { _0: "LowerRightArrow", _1: "↘" }, { _0: "Lscr", _1: "ℒ" }, { _0: "Lsh", _1: "↰" }, { _0: "Lstrok", _1: "Ł" }, { _0: "Lt", _1: "≪" }, { _0: "Map", _1: "⤅" }, { _0: "Mcy", _1: "М" }, { _0: "MediumSpace", _1: " " }, { _0: "Mellintrf", _1: "ℳ" }, { _0: "Mfr", _1: "𝔐" }, { _0: "MinusPlus", _1: "∓" }, { _0: "Mopf", _1: "𝕄" }, { _0: "Mscr", _1: "ℳ" }, { _0: "Mu", _1: "Μ" }, { _0: "NJcy", _1: "Њ" }, { _0: "Nacute", _1: "Ń" }, { _0: "Ncaron", _1: "Ň" }, { _0: "Ncedil", _1: "Ņ" }, { _0: "Ncy", _1: "Н" }, { _0: "NegativeMediumSpace", _1: "​" }, { _0: "NegativeThickSpace", _1: "​" }, { _0: "NegativeThinSpace", _1: "​" }, { _0: "NegativeVeryThinSpace", _1: "​" }, { _0: "NestedGreaterGreater", _1: "≫" }, { _0: "NestedLessLess", _1: "≪" }, { _0: "NewLine", _1: "\n" }, { _0: "Nfr", _1: "𝔑" }, { _0: "NoBreak", _1: "⁠" }, { _0: "NonBreakingSpace", _1: " " }, { _0: "Nopf", _1: "ℕ" }, { _0: "Not", _1: "⫬" }, { _0: "NotCongruent", _1: "≢" }, { _0: "NotCupCap", _1: "≭" }, { _0: "NotDoubleVerticalBar", _1: "∦" }, { _0: "NotElement", _1: "∉" }, { _0: "NotEqual", _1: "≠" }, { _0: "NotEqualTilde", _1: "≂̸" }, { _0: "NotExists", _1: "∄" }, { _0: "NotGreater", _1: "≯" }, { _0: "NotGreaterEqual", _1: "≱" }, { _0: "NotGreaterFullEqual", _1: "≧̸" }, { _0: "NotGreaterGreater", _1: "≫̸" }, { _0: "NotGreaterLess", _1: "≹" }, { _0: "NotGreaterSlantEqual", _1: "⩾̸" }, { _0: "NotGreaterTilde", _1: "≵" }, { _0: "NotHumpDownHump", _1: "≎̸" }, { _0: "NotHumpEqual", _1: "≏̸" }, { _0: "NotLeftTriangle", _1: "⋪" }, { _0: "NotLeftTriangleBar", _1: "⧏̸" }, { _0: "NotLeftTriangleEqual", _1: "⋬" }, { _0: "NotLess", _1: "≮" }, { _0: "NotLessEqual", _1: "≰" }, { _0: "NotLessGreater", _1: "≸" }, { _0: "NotLessLess", _1: "≪̸" }, { _0: "NotLessSlantEqual", _1: "⩽̸" }, { _0: "NotLessTilde", _1: "≴" }, { _0: "NotNestedGreaterGreater", _1: "⪢̸" }, { _0: "NotNestedLessLess", _1: "⪡̸" }, { _0: "NotPrecedes", _1: "⊀" }, { _0: "NotPrecedesEqual", _1: "⪯̸" }, { _0: "NotPrecedesSlantEqual", _1: "⋠" }, { _0: "NotReverseElement", _1: "∌" }, { _0: "NotRightTriangle", _1: "⋫" }, { _0: "NotRightTriangleBar", _1: "⧐̸" }, { _0: "NotRightTriangleEqual", _1: "⋭" }, { _0: "NotSquareSubset", _1: "⊏̸" }, { _0: "NotSquareSubsetEqual", _1: "⋢" }, { _0: "NotSquareSuperset", _1: "⊐̸" }, { _0: "NotSquareSupersetEqual", _1: "⋣" }, { _0: "NotSubset", _1: "⊂⃒" }, { _0: "NotSubsetEqual", _1: "⊈" }, { _0: "NotSucceeds", _1: "⊁" }, { _0: "NotSucceedsEqual", _1: "⪰̸" }, { _0: "NotSucceedsSlantEqual", _1: "⋡" }, { _0: "NotSucceedsTilde", _1: "≿̸" }, { _0: "NotSuperset", _1: "⊃⃒" }, { _0: "NotSupersetEqual", _1: "⊉" }, { _0: "NotTilde", _1: "≁" }, { _0: "NotTildeEqual", _1: "≄" }, { _0: "NotTildeFullEqual", _1: "≇" }, { _0: "NotTildeTilde", _1: "≉" }, { _0: "NotVerticalBar", _1: "∤" }, { _0: "Nscr", _1: "𝒩" }, { _0: "Ntilde", _1: "Ñ" }, { _0: "Nu", _1: "Ν" }, { _0: "OElig", _1: "Œ" }, { _0: "Oacute", _1: "Ó" }, { _0: "Ocirc", _1: "Ô" }, { _0: "Ocy", _1: "О" }, { _0: "Odblac", _1: "Ő" }, { _0: "Ofr", _1: "𝔒" }, { _0: "Ograve", _1: "Ò" }, { _0: "Omacr", _1: "Ō" }, { _0: "Omega", _1: "Ω" }, { _0: "Omicron", _1: "Ο" }, { _0: "Oopf", _1: "𝕆" }, { _0: "OpenCurlyDoubleQuote", _1: "“" }, { _0: "OpenCurlyQuote", _1: "‘" }, { _0: "Or", _1: "⩔" }, { _0: "Oscr", _1: "𝒪" }, { _0: "Oslash", _1: "Ø" }, { _0: "Otilde", _1: "Õ" }, { _0: "Otimes", _1: "⨷" }, { _0: "Ouml", _1: "Ö" }, { _0: "OverBar", _1: "‾" }, { _0: "OverBrace", _1: "⏞" }, { _0: "OverBracket", _1: "⎴" }, { _0: "OverParenthesis", _1: "⏜" }, { _0: "PartialD", _1: "∂" }, { _0: "Pcy", _1: "П" }, { _0: "Pfr", _1: "𝔓" }, { _0: "Phi", _1: "Φ" }, { _0: "Pi", _1: "Π" }, { _0: "PlusMinus", _1: "±" }, { _0: "Poincareplane", _1: "ℌ" }, { _0: "Popf", _1: "ℙ" }, { _0: "Pr", _1: "⪻" }, { _0: "Precedes", _1: "≺" }, { _0: "PrecedesEqual", _1: "⪯" }, { _0: "PrecedesSlantEqual", _1: "≼" }, { _0: "PrecedesTilde", _1: "≾" }, { _0: "Prime", _1: "″" }, { _0: "Product", _1: "∏" }, { _0: "Proportion", _1: "∷" }, { _0: "Proportional", _1: "∝" }, { _0: "Pscr", _1: "𝒫" }, { _0: "Psi", _1: "Ψ" }, { _0: "QUOT", _1: "\"" }, { _0: "Qfr", _1: "𝔔" }, { _0: "Qopf", _1: "ℚ" }, { _0: "Qscr", _1: "𝒬" }, { _0: "RBarr", _1: "⤐" }, { _0: "REG", _1: "®" }, { _0: "Racute", _1: "Ŕ" }, { _0: "Rang", _1: "⟫" }, { _0: "Rarr", _1: "↠" }, { _0: "Rarrtl", _1: "⤖" }, { _0: "Rcaron", _1: "Ř" }, { _0: "Rcedil", _1: "Ŗ" }, { _0: "Rcy", _1: "Р" }, { _0: "Re", _1: "ℜ" }, { _0: "ReverseElement", _1: "∋" }, { _0: "ReverseEquilibrium", _1: "⇋" }, { _0: "ReverseUpEquilibrium", _1: "⥯" }, { _0: "Rfr", _1: "ℜ" }, { _0: "Rho", _1: "Ρ" }, { _0: "RightAngleBracket", _1: "⟩" }, { _0: "RightArrow", _1: "→" }, { _0: "RightArrowBar", _1: "⇥" }, { _0: "RightArrowLeftArrow", _1: "⇄" }, { _0: "RightCeiling", _1: "⌉" }, { _0: "RightDoubleBracket", _1: "⟧" }, { _0: "RightDownTeeVector", _1: "⥝" }, { _0: "RightDownVector", _1: "⇂" }, { _0: "RightDownVectorBar", _1: "⥕" }, { _0: "RightFloor", _1: "⌋" }, { _0: "RightTee", _1: "⊢" }, { _0: "RightTeeArrow", _1: "↦" }, { _0: "RightTeeVector", _1: "⥛" }, { _0: "RightTriangle", _1: "⊳" }, { _0: "RightTriangleBar", _1: "⧐" }, { _0: "RightTriangleEqual", _1: "⊵" }, { _0: "RightUpDownVector", _1: "⥏" }, { _0: "RightUpTeeVector", _1: "⥜" }, { _0: "RightUpVector", _1: "↾" }, { _0: "RightUpVectorBar", _1: "⥔" }, { _0: "RightVector", _1: "⇀" }, { _0: "RightVectorBar", _1: "⥓" }, { _0: "Rightarrow", _1: "⇒" }, { _0: "Ropf", _1: "ℝ" }, { _0: "RoundImplies", _1: "⥰" }, { _0: "Rrightarrow", _1: "⇛" }, { _0: "Rscr", _1: "ℛ" }, { _0: "Rsh", _1: "↱" }, { _0: "RuleDelayed", _1: "⧴" }, { _0: "SHCHcy", _1: "Щ" }, { _0: "SHcy", _1: "Ш" }, { _0: "SOFTcy", _1: "Ь" }, { _0: "Sacute", _1: "Ś" }, { _0: "Sc", _1: "⪼" }, { _0: "Scaron", _1: "Š" }, { _0: "Scedil", _1: "Ş" }, { _0: "Scirc", _1: "Ŝ" }, { _0: "Scy", _1: "С" }, { _0: "Sfr", _1: "𝔖" }, { _0: "ShortDownArrow", _1: "↓" }, { _0: "ShortLeftArrow", _1: "←" }, { _0: "ShortRightArrow", _1: "→" }, { _0: "ShortUpArrow", _1: "↑" }, { _0: "Sigma", _1: "Σ" }, { _0: "SmallCircle", _1: "∘" }, { _0: "Sopf", _1: "𝕊" }, { _0: "Sqrt", _1: "√" }, { _0: "Square", _1: "□" }, { _0: "SquareIntersection", _1: "⊓" }, { _0: "SquareSubset", _1: "⊏" }, { _0: "SquareSubsetEqual", _1: "⊑" }, { _0: "SquareSuperset", _1: "⊐" }, { _0: "SquareSupersetEqual", _1: "⊒" }, { _0: "SquareUnion", _1: "⊔" }, { _0: "Sscr", _1: "𝒮" }, { _0: "Star", _1: "⋆" }, { _0: "Sub", _1: "⋐" }, { _0: "Subset", _1: "⋐" }, { _0: "SubsetEqual", _1: "⊆" }, { _0: "Succeeds", _1: "≻" }, { _0: "SucceedsEqual", _1: "⪰" }, { _0: "SucceedsSlantEqual", _1: "≽" }, { _0: "SucceedsTilde", _1: "≿" }, { _0: "SuchThat", _1: "∋" }, { _0: "Sum", _1: "∑" }, { _0: "Sup", _1: "⋑" }, { _0: "Superset", _1: "⊃" }, { _0: "SupersetEqual", _1: "⊇" }, { _0: "Supset", _1: "⋑" }, { _0: "THORN", _1: "Þ" }, { _0: "TRADE", _1: "™" }, { _0: "TSHcy", _1: "Ћ" }, { _0: "TScy", _1: "Ц" }, { _0: "Tab", _1: "\t" }, { _0: "Tau", _1: "Τ" }, { _0: "Tcaron", _1: "Ť" }, { _0: "Tcedil", _1: "Ţ" }, { _0: "Tcy", _1: "Т" }, { _0: "Tfr", _1: "𝔗" }, { _0: "Therefore", _1: "∴" }, { _0: "Theta", _1: "Θ" }, { _0: "ThickSpace", _1: "  " }, { _0: "ThinSpace", _1: " " }, { _0: "Tilde", _1: "∼" }, { _0: "TildeEqual", _1: "≃" }, { _0: "TildeFullEqual", _1: "≅" }, { _0: "TildeTilde", _1: "≈" }, { _0: "Topf", _1: "𝕋" }, { _0: "TripleDot", _1: "⃛" }, { _0: "Tscr", _1: "𝒯" }, { _0: "Tstrok", _1: "Ŧ" }, { _0: "Uacute", _1: "Ú" }, { _0: "Uarr", _1: "↟" }, { _0: "Uarrocir", _1: "⥉" }, { _0: "Ubrcy", _1: "Ў" }, { _0: "Ubreve", _1: "Ŭ" }, { _0: "Ucirc", _1: "Û" }, { _0: "Ucy", _1: "У" }, { _0: "Udblac", _1: "Ű" }, { _0: "Ufr", _1: "𝔘" }, { _0: "Ugrave", _1: "Ù" }, { _0: "Umacr", _1: "Ū" }, { _0: "UnderBar", _1: "_" }, { _0: "UnderBrace", _1: "⏟" }, { _0: "UnderBracket", _1: "⎵" }, { _0: "UnderParenthesis", _1: "⏝" }, { _0: "Union", _1: "⋃" }, { _0: "UnionPlus", _1: "⊎" }, { _0: "Uogon", _1: "Ų" }, { _0: "Uopf", _1: "𝕌" }, { _0: "UpArrow", _1: "↑" }, { _0: "UpArrowBar", _1: "⤒" }, { _0: "UpArrowDownArrow", _1: "⇅" }, { _0: "UpDownArrow", _1: "↕" }, { _0: "UpEquilibrium", _1: "⥮" }, { _0: "UpTee", _1: "⊥" }, { _0: "UpTeeArrow", _1: "↥" }, { _0: "Uparrow", _1: "⇑" }, { _0: "Updownarrow", _1: "⇕" }, { _0: "UpperLeftArrow", _1: "↖" }, { _0: "UpperRightArrow", _1: "↗" }, { _0: "Upsi", _1: "ϒ" }, { _0: "Upsilon", _1: "Υ" }, { _0: "Uring", _1: "Ů" }, { _0: "Uscr", _1: "𝒰" }, { _0: "Utilde", _1: "Ũ" }, { _0: "Uuml", _1: "Ü" }, { _0: "VDash", _1: "⊫" }, { _0: "Vbar", _1: "⫫" }, { _0: "Vcy", _1: "В" }, { _0: "Vdash", _1: "⊩" }, { _0: "Vdashl", _1: "⫦" }, { _0: "Vee", _1: "⋁" }, { _0: "Verbar", _1: "‖" }, { _0: "Vert", _1: "‖" }, { _0: "VerticalBar", _1: "∣" }, { _0: "VerticalLine", _1: "|" }, { _0: "VerticalSeparator", _1: "❘" }, { _0: "VerticalTilde", _1: "≀" }, { _0: "VeryThinSpace", _1: " " }, { _0: "Vfr", _1: "𝔙" }, { _0: "Vopf", _1: "𝕍" }, { _0: "Vscr", _1: "𝒱" }, { _0: "Vvdash", _1: "⊪" }, { _0: "Wcirc", _1: "Ŵ" }, { _0: "Wedge", _1: "⋀" }, { _0: "Wfr", _1: "𝔚" }, { _0: "Wopf", _1: "𝕎" }, { _0: "Wscr", _1: "𝒲" }, { _0: "Xfr", _1: "𝔛" }, { _0: "Xi", _1: "Ξ" }, { _0: "Xopf", _1: "𝕏" }, { _0: "Xscr", _1: "𝒳" }, { _0: "YAcy", _1: "Я" }, { _0: "YIcy", _1: "Ї" }, { _0: "YUcy", _1: "Ю" }, { _0: "Yacute", _1: "Ý" }, { _0: "Ycirc", _1: "Ŷ" }, { _0: "Ycy", _1: "Ы" }, { _0: "Yfr", _1: "𝔜" }, { _0: "Yopf", _1: "𝕐" }, { _0: "Yscr", _1: "𝒴" }, { _0: "Yuml", _1: "Ÿ" }, { _0: "ZHcy", _1: "Ж" }, { _0: "Zacute", _1: "Ź" }, { _0: "Zcaron", _1: "Ž" }, { _0: "Zcy", _1: "З" }, { _0: "Zdot", _1: "Ż" }, { _0: "ZeroWidthSpace", _1: "​" }, { _0: "Zeta", _1: "Ζ" }, { _0: "Zfr", _1: "ℨ" }, { _0: "Zopf", _1: "ℤ" }, { _0: "Zscr", _1: "𝒵" }, { _0: "aacute", _1: "á" }, { _0: "abreve", _1: "ă" }, { _0: "ac", _1: "∾" }, { _0: "acE", _1: "∾̳" }, { _0: "acd", _1: "∿" }, { _0: "acirc", _1: "â" }, { _0: "acute", _1: "´" }, { _0: "acy", _1: "а" }, { _0: "aelig", _1: "æ" }, { _0: "af", _1: "⁡" }, { _0: "afr", _1: "𝔞" }, { _0: "agrave", _1: "à" }, { _0: "alefsym", _1: "ℵ" }, { _0: "aleph", _1: "ℵ" }, { _0: "alpha", _1: "α" }, { _0: "amacr", _1: "ā" }, { _0: "amalg", _1: "⨿" }, { _0: "amp", _1: "&" }, { _0: "and", _1: "∧" }, { _0: "andand", _1: "⩕" }, { _0: "andd", _1: "⩜" }, { _0: "andslope", _1: "⩘" }, { _0: "andv", _1: "⩚" }, { _0: "ang", _1: "∠" }, { _0: "ange", _1: "⦤" }, { _0: "angle", _1: "∠" }, { _0: "angmsd", _1: "∡" }, { _0: "angmsdaa", _1: "⦨" }, { _0: "angmsdab", _1: "⦩" }, { _0: "angmsdac", _1: "⦪" }, { _0: "angmsdad", _1: "⦫" }, { _0: "angmsdae", _1: "⦬" }, { _0: "angmsdaf", _1: "⦭" }, { _0: "angmsdag", _1: "⦮" }, { _0: "angmsdah", _1: "⦯" }, { _0: "angrt", _1: "∟" }, { _0: "angrtvb", _1: "⊾" }, { _0: "angrtvbd", _1: "⦝" }, { _0: "angsph", _1: "∢" }, { _0: "angst", _1: "Å" }, { _0: "angzarr", _1: "⍼" }, { _0: "aogon", _1: "ą" }, { _0: "aopf", _1: "𝕒" }, { _0: "ap", _1: "≈" }, { _0: "apE", _1: "⩰" }, { _0: "apacir", _1: "⩯" }, { _0: "ape", _1: "≊" }, { _0: "apid", _1: "≋" }, { _0: "apos", _1: "'" }, { _0: "approx", _1: "≈" }, { _0: "approxeq", _1: "≊" }, { _0: "aring", _1: "å" }, { _0: "ascr", _1: "𝒶" }, { _0: "ast", _1: "*" }, { _0: "asymp", _1: "≈" }, { _0: "asympeq", _1: "≍" }, { _0: "atilde", _1: "ã" }, { _0: "auml", _1: "ä" }, { _0: "awconint", _1: "∳" }, { _0: "awint", _1: "⨑" }, { _0: "bNot", _1: "⫭" }, { _0: "backcong", _1: "≌" }, { _0: "backepsilon", _1: "϶" }, { _0: "backprime", _1: "‵" }, { _0: "backsim", _1: "∽" }, { _0: "backsimeq", _1: "⋍" }, { _0: "barvee", _1: "⊽" }, { _0: "barwed", _1: "⌅" }, { _0: "barwedge", _1: "⌅" }, { _0: "bbrk", _1: "⎵" }, { _0: "bbrktbrk", _1: "⎶" }, { _0: "bcong", _1: "≌" }, { _0: "bcy", _1: "б" }, { _0: "bdquo", _1: "„" }, { _0: "becaus", _1: "∵" }, { _0: "because", _1: "∵" }, { _0: "bemptyv", _1: "⦰" }, { _0: "bepsi", _1: "϶" }, { _0: "bernou", _1: "ℬ" }, { _0: "beta", _1: "β" }, { _0: "beth", _1: "ℶ" }, { _0: "between", _1: "≬" }, { _0: "bfr", _1: "𝔟" }, { _0: "bigcap", _1: "⋂" }, { _0: "bigcirc", _1: "◯" }, { _0: "bigcup", _1: "⋃" }, { _0: "bigodot", _1: "⨀" }, { _0: "bigoplus", _1: "⨁" }, { _0: "bigotimes", _1: "⨂" }, { _0: "bigsqcup", _1: "⨆" }, { _0: "bigstar", _1: "★" }, { _0: "bigtriangledown", _1: "▽" }, { _0: "bigtriangleup", _1: "△" }, { _0: "biguplus", _1: "⨄" }, { _0: "bigvee", _1: "⋁" }, { _0: "bigwedge", _1: "⋀" }, { _0: "bkarow", _1: "⤍" }, { _0: "blacklozenge", _1: "⧫" }, { _0: "blacksquare", _1: "▪" }, { _0: "blacktriangle", _1: "▴" }, { _0: "blacktriangledown", _1: "▾" }, { _0: "blacktriangleleft", _1: "◂" }, { _0: "blacktriangleright", _1: "▸" }, { _0: "blank", _1: "␣" }, { _0: "blk12", _1: "▒" }, { _0: "blk14", _1: "░" }, { _0: "blk34", _1: "▓" }, { _0: "block", _1: "█" }, { _0: "bne", _1: "=⃥" }, { _0: "bnequiv", _1: "≡⃥" }, { _0: "bnot", _1: "⌐" }, { _0: "bopf", _1: "𝕓" }, { _0: "bot", _1: "⊥" }, { _0: "bottom", _1: "⊥" }, { _0: "bowtie", _1: "⋈" }, { _0: "boxDL", _1: "╗" }, { _0: "boxDR", _1: "╔" }, { _0: "boxDl", _1: "╖" }, { _0: "boxDr", _1: "╓" }, { _0: "boxH", _1: "═" }, { _0: "boxHD", _1: "╦" }, { _0: "boxHU", _1: "╩" }, { _0: "boxHd", _1: "╤" }, { _0: "boxHu", _1: "╧" }, { _0: "boxUL", _1: "╝" }, { _0: "boxUR", _1: "╚" }, { _0: "boxUl", _1: "╜" }, { _0: "boxUr", _1: "╙" }, { _0: "boxV", _1: "║" }, { _0: "boxVH", _1: "╬" }, { _0: "boxVL", _1: "╣" }, { _0: "boxVR", _1: "╠" }, { _0: "boxVh", _1: "╫" }, { _0: "boxVl", _1: "╢" }, { _0: "boxVr", _1: "╟" }, { _0: "boxbox", _1: "⧉" }, { _0: "boxdL", _1: "╕" }, { _0: "boxdR", _1: "╒" }, { _0: "boxdl", _1: "┐" }, { _0: "boxdr", _1: "┌" }, { _0: "boxh", _1: "─" }, { _0: "boxhD", _1: "╥" }, { _0: "boxhU", _1: "╨" }, { _0: "boxhd", _1: "┬" }, { _0: "boxhu", _1: "┴" }, { _0: "boxminus", _1: "⊟" }, { _0: "boxplus", _1: "⊞" }, { _0: "boxtimes", _1: "⊠" }, { _0: "boxuL", _1: "╛" }, { _0: "boxuR", _1: "╘" }, { _0: "boxul", _1: "┘" }, { _0: "boxur", _1: "└" }, { _0: "boxv", _1: "│" }, { _0: "boxvH", _1: "╪" }, { _0: "boxvL", _1: "╡" }, { _0: "boxvR", _1: "╞" }, { _0: "boxvh", _1: "┼" }, { _0: "boxvl", _1: "┤" }, { _0: "boxvr", _1: "├" }, { _0: "bprime", _1: "‵" }, { _0: "breve", _1: "˘" }, { _0: "brvbar", _1: "¦" }, { _0: "bscr", _1: "𝒷" }, { _0: "bsemi", _1: "⁏" }, { _0: "bsim", _1: "∽" }, { _0: "bsime", _1: "⋍" }, { _0: "bsol", _1: "\\" }, { _0: "bsolb", _1: "⧅" }, { _0: "bsolhsub", _1: "⟈" }, { _0: "bull", _1: "•" }, { _0: "bullet", _1: "•" }, { _0: "bump", _1: "≎" }, { _0: "bumpE", _1: "⪮" }, { _0: "bumpe", _1: "≏" }, { _0: "bumpeq", _1: "≏" }, { _0: "cacute", _1: "ć" }, { _0: "cap", _1: "∩" }, { _0: "capand", _1: "⩄" }, { _0: "capbrcup", _1: "⩉" }, { _0: "capcap", _1: "⩋" }, { _0: "capcup", _1: "⩇" }, { _0: "capdot", _1: "⩀" }, { _0: "caps", _1: "∩︀" }, { _0: "caret", _1: "⁁" }, { _0: "caron", _1: "ˇ" }, { _0: "ccaps", _1: "⩍" }, { _0: "ccaron", _1: "č" }, { _0: "ccedil", _1: "ç" }, { _0: "ccirc", _1: "ĉ" }, { _0: "ccups", _1: "⩌" }, { _0: "ccupssm", _1: "⩐" }, { _0: "cdot", _1: "ċ" }, { _0: "cedil", _1: "¸" }, { _0: "cemptyv", _1: "⦲" }, { _0: "cent", _1: "¢" }, { _0: "centerdot", _1: "·" }, { _0: "cfr", _1: "𝔠" }, { _0: "chcy", _1: "ч" }, { _0: "check", _1: "✓" }, { _0: "checkmark", _1: "✓" }, { _0: "chi", _1: "χ" }, { _0: "cir", _1: "○" }, { _0: "cirE", _1: "⧃" }, { _0: "circ", _1: "ˆ" }, { _0: "circeq", _1: "≗" }, { _0: "circlearrowleft", _1: "↺" }, { _0: "circlearrowright", _1: "↻" }, { _0: "circledR", _1: "®" }, { _0: "circledS", _1: "Ⓢ" }, { _0: "circledast", _1: "⊛" }, { _0: "circledcirc", _1: "⊚" }, { _0: "circleddash", _1: "⊝" }, { _0: "cire", _1: "≗" }, { _0: "cirfnint", _1: "⨐" }, { _0: "cirmid", _1: "⫯" }, { _0: "cirscir", _1: "⧂" }, { _0: "clubs", _1: "♣" }, { _0: "clubsuit", _1: "♣" }, { _0: "colon", _1: ":" }, { _0: "colone", _1: "≔" }, { _0: "coloneq", _1: "≔" }, { _0: "comma", _1: "," }, { _0: "commat", _1: "@" }, { _0: "comp", _1: "∁" }, { _0: "compfn", _1: "∘" }, { _0: "complement", _1: "∁" }, { _0: "complexes", _1: "ℂ" }, { _0: "cong", _1: "≅" }, { _0: "congdot", _1: "⩭" }, { _0: "conint", _1: "∮" }, { _0: "copf", _1: "𝕔" }, { _0: "coprod", _1: "∐" }, { _0: "copy", _1: "©" }, { _0: "copysr", _1: "℗" }, { _0: "crarr", _1: "↵" }, { _0: "cross", _1: "✗" }, { _0: "cscr", _1: "𝒸" }, { _0: "csub", _1: "⫏" }, { _0: "csube", _1: "⫑" }, { _0: "csup", _1: "⫐" }, { _0: "csupe", _1: "⫒" }, { _0: "ctdot", _1: "⋯" }, { _0: "cudarrl", _1: "⤸" }, { _0: "cudarrr", _1: "⤵" }, { _0: "cuepr", _1: "⋞" }, { _0: "cuesc", _1: "⋟" }, { _0: "cularr", _1: "↶" }, { _0: "cularrp", _1: "⤽" }, { _0: "cup", _1: "∪" }, { _0: "cupbrcap", _1: "⩈" }, { _0: "cupcap", _1: "⩆" }, { _0: "cupcup", _1: "⩊" }, { _0: "cupdot", _1: "⊍" }, { _0: "cupor", _1: "⩅" }, { _0: "cups", _1: "∪︀" }, { _0: "curarr", _1: "↷" }, { _0: "curarrm", _1: "⤼" }, { _0: "curlyeqprec", _1: "⋞" }, { _0: "curlyeqsucc", _1: "⋟" }, { _0: "curlyvee", _1: "⋎" }, { _0: "curlywedge", _1: "⋏" }, { _0: "curren", _1: "¤" }, { _0: "curvearrowleft", _1: "↶" }, { _0: "curvearrowright", _1: "↷" }, { _0: "cuvee", _1: "⋎" }, { _0: "cuwed", _1: "⋏" }, { _0: "cwconint", _1: "∲" }, { _0: "cwint", _1: "∱" }, { _0: "cylcty", _1: "⌭" }, { _0: "dArr", _1: "⇓" }, { _0: "dHar", _1: "⥥" }, { _0: "dagger", _1: "†" }, { _0: "daleth", _1: "ℸ" }, { _0: "darr", _1: "↓" }, { _0: "dash", _1: "‐" }, { _0: "dashv", _1: "⊣" }, { _0: "dbkarow", _1: "⤏" }, { _0: "dblac", _1: "˝" }, { _0: "dcaron", _1: "ď" }, { _0: "dcy", _1: "д" }, { _0: "dd", _1: "ⅆ" }, { _0: "ddagger", _1: "‡" }, { _0: "ddarr", _1: "⇊" }, { _0: "ddotseq", _1: "⩷" }, { _0: "deg", _1: "°" }, { _0: "delta", _1: "δ" }, { _0: "demptyv", _1: "⦱" }, { _0: "dfisht", _1: "⥿" }, { _0: "dfr", _1: "𝔡" }, { _0: "dharl", _1: "⇃" }, { _0: "dharr", _1: "⇂" }, { _0: "diam", _1: "⋄" }, { _0: "diamond", _1: "⋄" }, { _0: "diamondsuit", _1: "♦" }, { _0: "diams", _1: "♦" }, { _0: "die", _1: "¨" }, { _0: "digamma", _1: "ϝ" }, { _0: "disin", _1: "⋲" }, { _0: "div", _1: "÷" }, { _0: "divide", _1: "÷" }, { _0: "divideontimes", _1: "⋇" }, { _0: "divonx", _1: "⋇" }, { _0: "djcy", _1: "ђ" }, { _0: "dlcorn", _1: "⌞" }, { _0: "dlcrop", _1: "⌍" }, { _0: "dollar", _1: "$" }, { _0: "dopf", _1: "𝕕" }, { _0: "dot", _1: "˙" }, { _0: "doteq", _1: "≐" }, { _0: "doteqdot", _1: "≑" }, { _0: "dotminus", _1: "∸" }, { _0: "dotplus", _1: "∔" }, { _0: "dotsquare", _1: "⊡" }, { _0: "doublebarwedge", _1: "⌆" }, { _0: "downarrow", _1: "↓" }, { _0: "downdownarrows", _1: "⇊" }, { _0: "downharpoonleft", _1: "⇃" }, { _0: "downharpoonright", _1: "⇂" }, { _0: "drbkarow", _1: "⤐" }, { _0: "drcorn", _1: "⌟" }, { _0: "drcrop", _1: "⌌" }, { _0: "dscr", _1: "𝒹" }, { _0: "dscy", _1: "ѕ" }, { _0: "dsol", _1: "⧶" }, { _0: "dstrok", _1: "đ" }, { _0: "dtdot", _1: "⋱" }, { _0: "dtri", _1: "▿" }, { _0: "dtrif", _1: "▾" }, { _0: "duarr", _1: "⇵" }, { _0: "duhar", _1: "⥯" }, { _0: "dwangle", _1: "⦦" }, { _0: "dzcy", _1: "џ" }, { _0: "dzigrarr", _1: "⟿" }, { _0: "eDDot", _1: "⩷" }, { _0: "eDot", _1: "≑" }, { _0: "eacute", _1: "é" }, { _0: "easter", _1: "⩮" }, { _0: "ecaron", _1: "ě" }, { _0: "ecir", _1: "≖" }, { _0: "ecirc", _1: "ê" }, { _0: "ecolon", _1: "≕" }, { _0: "ecy", _1: "э" }, { _0: "edot", _1: "ė" }, { _0: "ee", _1: "ⅇ" }, { _0: "efDot", _1: "≒" }, { _0: "efr", _1: "𝔢" }, { _0: "eg", _1: "⪚" }, { _0: "egrave", _1: "è" }, { _0: "egs", _1: "⪖" }, { _0: "egsdot", _1: "⪘" }, { _0: "el", _1: "⪙" }, { _0: "elinters", _1: "⏧" }, { _0: "ell", _1: "ℓ" }, { _0: "els", _1: "⪕" }, { _0: "elsdot", _1: "⪗" }, { _0: "emacr", _1: "ē" }, { _0: "empty", _1: "∅" }, { _0: "emptyset", _1: "∅" }, { _0: "emptyv", _1: "∅" }, { _0: "emsp", _1: " " }, { _0: "emsp13", _1: " " }, { _0: "emsp14", _1: " " }, { _0: "eng", _1: "ŋ" }, { _0: "ensp", _1: " " }, { _0: "eogon", _1: "ę" }, { _0: "eopf", _1: "𝕖" }, { _0: "epar", _1: "⋕" }, { _0: "eparsl", _1: "⧣" }, { _0: "eplus", _1: "⩱" }, { _0: "epsi", _1: "ε" }, { _0: "epsilon", _1: "ε" }, { _0: "epsiv", _1: "ϵ" }, { _0: "eqcirc", _1: "≖" }, { _0: "eqcolon", _1: "≕" }, { _0: "eqsim", _1: "≂" }, { _0: "eqslantgtr", _1: "⪖" }, { _0: "eqslantless", _1: "⪕" }, { _0: "equals", _1: "=" }, { _0: "equest", _1: "≟" }, { _0: "equiv", _1: "≡" }, { _0: "equivDD", _1: "⩸" }, { _0: "eqvparsl", _1: "⧥" }, { _0: "erDot", _1: "≓" }, { _0: "erarr", _1: "⥱" }, { _0: "escr", _1: "ℯ" }, { _0: "esdot", _1: "≐" }, { _0: "esim", _1: "≂" }, { _0: "eta", _1: "η" }, { _0: "eth", _1: "ð" }, { _0: "euml", _1: "ë" }, { _0: "euro", _1: "€" }, { _0: "excl", _1: "!" }, { _0: "exist", _1: "∃" }, { _0: "expectation", _1: "ℰ" }, { _0: "exponentiale", _1: "ⅇ" }, { _0: "fallingdotseq", _1: "≒" }, { _0: "fcy", _1: "ф" }, { _0: "female", _1: "♀" }, { _0: "ffilig", _1: "ﬃ" }, { _0: "fflig", _1: "ﬀ" }, { _0: "ffllig", _1: "ﬄ" }, { _0: "ffr", _1: "𝔣" }, { _0: "filig", _1: "ﬁ" }, { _0: "fjlig", _1: "fj" }, { _0: "flat", _1: "♭" }, { _0: "fllig", _1: "ﬂ" }, { _0: "fltns", _1: "▱" }, { _0: "fnof", _1: "ƒ" }, { _0: "fopf", _1: "𝕗" }, { _0: "forall", _1: "∀" }, { _0: "fork", _1: "⋔" }, { _0: "forkv", _1: "⫙" }, { _0: "fpartint", _1: "⨍" }, { _0: "frac12", _1: "½" }, { _0: "frac13", _1: "⅓" }, { _0: "frac14", _1: "¼" }, { _0: "frac15", _1: "⅕" }, { _0: "frac16", _1: "⅙" }, { _0: "frac18", _1: "⅛" }, { _0: "frac23", _1: "⅔" }, { _0: "frac25", _1: "⅖" }, { _0: "frac34", _1: "¾" }, { _0: "frac35", _1: "⅗" }, { _0: "frac38", _1: "⅜" }, { _0: "frac45", _1: "⅘" }, { _0: "frac56", _1: "⅚" }, { _0: "frac58", _1: "⅝" }, { _0: "frac78", _1: "⅞" }, { _0: "frasl", _1: "⁄" }, { _0: "frown", _1: "⌢" }, { _0: "fscr", _1: "𝒻" }, { _0: "gE", _1: "≧" }, { _0: "gEl", _1: "⪌" }, { _0: "gacute", _1: "ǵ" }, { _0: "gamma", _1: "γ" }, { _0: "gammad", _1: "ϝ" }, { _0: "gap", _1: "⪆" }, { _0: "gbreve", _1: "ğ" }, { _0: "gcirc", _1: "ĝ" }, { _0: "gcy", _1: "г" }, { _0: "gdot", _1: "ġ" }, { _0: "ge", _1: "≥" }, { _0: "gel", _1: "⋛" }, { _0: "geq", _1: "≥" }, { _0: "geqq", _1: "≧" }, { _0: "geqslant", _1: "⩾" }, { _0: "ges", _1: "⩾" }, { _0: "gescc", _1: "⪩" }, { _0: "gesdot", _1: "⪀" }, { _0: "gesdoto", _1: "⪂" }, { _0: "gesdotol", _1: "⪄" }, { _0: "gesl", _1: "⋛︀" }, { _0: "gesles", _1: "⪔" }, { _0: "gfr", _1: "𝔤" }, { _0: "gg", _1: "≫" }, { _0: "ggg", _1: "⋙" }, { _0: "gimel", _1: "ℷ" }, { _0: "gjcy", _1: "ѓ" }, { _0: "gl", _1: "≷" }, { _0: "glE", _1: "⪒" }, { _0: "gla", _1: "⪥" }, { _0: "glj", _1: "⪤" }, { _0: "gnE", _1: "≩" }, { _0: "gnap", _1: "⪊" }, { _0: "gnapprox", _1: "⪊" }, { _0: "gne", _1: "⪈" }, { _0: "gneq", _1: "⪈" }, { _0: "gneqq", _1: "≩" }, { _0: "gnsim", _1: "⋧" }, { _0: "gopf", _1: "𝕘" }, { _0: "grave", _1: "`" }, { _0: "gscr", _1: "ℊ" }, { _0: "gsim", _1: "≳" }, { _0: "gsime", _1: "⪎" }, { _0: "gsiml", _1: "⪐" }, { _0: "gt", _1: ">" }, { _0: "gtcc", _1: "⪧" }, { _0: "gtcir", _1: "⩺" }, { _0: "gtdot", _1: "⋗" }, { _0: "gtlPar", _1: "⦕" }, { _0: "gtquest", _1: "⩼" }, { _0: "gtrapprox", _1: "⪆" }, { _0: "gtrarr", _1: "⥸" }, { _0: "gtrdot", _1: "⋗" }, { _0: "gtreqless", _1: "⋛" }, { _0: "gtreqqless", _1: "⪌" }, { _0: "gtrless", _1: "≷" }, { _0: "gtrsim", _1: "≳" }, { _0: "gvertneqq", _1: "≩︀" }, { _0: "gvnE", _1: "≩︀" }, { _0: "hArr", _1: "⇔" }, { _0: "hairsp", _1: " " }, { _0: "half", _1: "½" }, { _0: "hamilt", _1: "ℋ" }, { _0: "hardcy", _1: "ъ" }, { _0: "harr", _1: "↔" }, { _0: "harrcir", _1: "⥈" }, { _0: "harrw", _1: "↭" }, { _0: "hbar", _1: "ℏ" }, { _0: "hcirc", _1: "ĥ" }, { _0: "hearts", _1: "♥" }, { _0: "heartsuit", _1: "♥" }, { _0: "hellip", _1: "…" }, { _0: "hercon", _1: "⊹" }, { _0: "hfr", _1: "𝔥" }, { _0: "hksearow", _1: "⤥" }, { _0: "hkswarow", _1: "⤦" }, { _0: "hoarr", _1: "⇿" }, { _0: "homtht", _1: "∻" }, { _0: "hookleftarrow", _1: "↩" }, { _0: "hookrightarrow", _1: "↪" }, { _0: "hopf", _1: "𝕙" }, { _0: "horbar", _1: "―" }, { _0: "hscr", _1: "𝒽" }, { _0: "hslash", _1: "ℏ" }, { _0: "hstrok", _1: "ħ" }, { _0: "hybull", _1: "⁃" }, { _0: "hyphen", _1: "‐" }, { _0: "iacute", _1: "í" }, { _0: "ic", _1: "⁣" }, { _0: "icirc", _1: "î" }, { _0: "icy", _1: "и" }, { _0: "iecy", _1: "е" }, { _0: "iexcl", _1: "¡" }, { _0: "iff", _1: "⇔" }, { _0: "ifr", _1: "𝔦" }, { _0: "igrave", _1: "ì" }, { _0: "ii", _1: "ⅈ" }, { _0: "iiiint", _1: "⨌" }, { _0: "iiint", _1: "∭" }, { _0: "iinfin", _1: "⧜" }, { _0: "iiota", _1: "℩" }, { _0: "ijlig", _1: "ĳ" }, { _0: "imacr", _1: "ī" }, { _0: "image", _1: "ℑ" }, { _0: "imagline", _1: "ℐ" }, { _0: "imagpart", _1: "ℑ" }, { _0: "imath", _1: "ı" }, { _0: "imof", _1: "⊷" }, { _0: "imped", _1: "Ƶ" }, { _0: "in", _1: "∈" }, { _0: "incare", _1: "℅" }, { _0: "infin", _1: "∞" }, { _0: "infintie", _1: "⧝" }, { _0: "inodot", _1: "ı" }, { _0: "int", _1: "∫" }, { _0: "intcal", _1: "⊺" }, { _0: "integers", _1: "ℤ" }, { _0: "intercal", _1: "⊺" }, { _0: "intlarhk", _1: "⨗" }, { _0: "intprod", _1: "⨼" }, { _0: "iocy", _1: "ё" }, { _0: "iogon", _1: "į" }, { _0: "iopf", _1: "𝕚" }, { _0: "iota", _1: "ι" }, { _0: "iprod", _1: "⨼" }, { _0: "iquest", _1: "¿" }, { _0: "iscr", _1: "𝒾" }, { _0: "isin", _1: "∈" }, { _0: "isinE", _1: "⋹" }, { _0: "isindot", _1: "⋵" }, { _0: "isins", _1: "⋴" }, { _0: "isinsv", _1: "⋳" }, { _0: "isinv", _1: "∈" }, { _0: "it", _1: "⁢" }, { _0: "itilde", _1: "ĩ" }, { _0: "iukcy", _1: "і" }, { _0: "iuml", _1: "ï" }, { _0: "jcirc", _1: "ĵ" }, { _0: "jcy", _1: "й" }, { _0: "jfr", _1: "𝔧" }, { _0: "jmath", _1: "ȷ" }, { _0: "jopf", _1: "𝕛" }, { _0: "jscr", _1: "𝒿" }, { _0: "jsercy", _1: "ј" }, { _0: "jukcy", _1: "є" }, { _0: "kappa", _1: "κ" }, { _0: "kappav", _1: "ϰ" }, { _0: "kcedil", _1: "ķ" }, { _0: "kcy", _1: "к" }, { _0: "kfr", _1: "𝔨" }, { _0: "kgreen", _1: "ĸ" }, { _0: "khcy", _1: "х" }, { _0: "kjcy", _1: "ќ" }, { _0: "kopf", _1: "𝕜" }, { _0: "kscr", _1: "𝓀" }, { _0: "lAarr", _1: "⇚" }, { _0: "lArr", _1: "⇐" }, { _0: "lAtail", _1: "⤛" }, { _0: "lBarr", _1: "⤎" }, { _0: "lE", _1: "≦" }, { _0: "lEg", _1: "⪋" }, { _0: "lHar", _1: "⥢" }, { _0: "lacute", _1: "ĺ" }, { _0: "laemptyv", _1: "⦴" }, { _0: "lagran", _1: "ℒ" }, { _0: "lambda", _1: "λ" }, { _0: "lang", _1: "⟨" }, { _0: "langd", _1: "⦑" }, { _0: "langle", _1: "⟨" }, { _0: "lap", _1: "⪅" }, { _0: "laquo", _1: "«" }, { _0: "larr", _1: "←" }, { _0: "larrb", _1: "⇤" }, { _0: "larrbfs", _1: "⤟" }, { _0: "larrfs", _1: "⤝" }, { _0: "larrhk", _1: "↩" }, { _0: "larrlp", _1: "↫" }, { _0: "larrpl", _1: "⤹" }, { _0: "larrsim", _1: "⥳" }, { _0: "larrtl", _1: "↢" }, { _0: "lat", _1: "⪫" }, { _0: "latail", _1: "⤙" }, { _0: "late", _1: "⪭" }, { _0: "lates", _1: "⪭︀" }, { _0: "lbarr", _1: "⤌" }, { _0: "lbbrk", _1: "❲" }, { _0: "lbrace", _1: "{" }, { _0: "lbrack", _1: "[" }, { _0: "lbrke", _1: "⦋" }, { _0: "lbrksld", _1: "⦏" }, { _0: "lbrkslu", _1: "⦍" }, { _0: "lcaron", _1: "ľ" }, { _0: "lcedil", _1: "ļ" }, { _0: "lceil", _1: "⌈" }, { _0: "lcub", _1: "{" }, { _0: "lcy", _1: "л" }, { _0: "ldca", _1: "⤶" }, { _0: "ldquo", _1: "“" }, { _0: "ldquor", _1: "„" }, { _0: "ldrdhar", _1: "⥧" }, { _0: "ldrushar", _1: "⥋" }, { _0: "ldsh", _1: "↲" }, { _0: "le", _1: "≤" }, { _0: "leftarrow", _1: "←" }, { _0: "leftarrowtail", _1: "↢" }, { _0: "leftharpoondown", _1: "↽" }, { _0: "leftharpoonup", _1: "↼" }, { _0: "leftleftarrows", _1: "⇇" }, { _0: "leftrightarrow", _1: "↔" }, { _0: "leftrightarrows", _1: "⇆" }, { _0: "leftrightharpoons", _1: "⇋" }, { _0: "leftrightsquigarrow", _1: "↭" }, { _0: "leftthreetimes", _1: "⋋" }, { _0: "leg", _1: "⋚" }, { _0: "leq", _1: "≤" }, { _0: "leqq", _1: "≦" }, { _0: "leqslant", _1: "⩽" }, { _0: "les", _1: "⩽" }, { _0: "lescc", _1: "⪨" }, { _0: "lesdot", _1: "⩿" }, { _0: "lesdoto", _1: "⪁" }, { _0: "lesdotor", _1: "⪃" }, { _0: "lesg", _1: "⋚︀" }, { _0: "lesges", _1: "⪓" }, { _0: "lessapprox", _1: "⪅" }, { _0: "lessdot", _1: "⋖" }, { _0: "lesseqgtr", _1: "⋚" }, { _0: "lesseqqgtr", _1: "⪋" }, { _0: "lessgtr", _1: "≶" }, { _0: "lesssim", _1: "≲" }, { _0: "lfisht", _1: "⥼" }, { _0: "lfloor", _1: "⌊" }, { _0: "lfr", _1: "𝔩" }, { _0: "lg", _1: "≶" }, { _0: "lgE", _1: "⪑" }, { _0: "lhard", _1: "↽" }, { _0: "lharu", _1: "↼" }, { _0: "lharul", _1: "⥪" }, { _0: "lhblk", _1: "▄" }, { _0: "ljcy", _1: "љ" }, { _0: "ll", _1: "≪" }, { _0: "llarr", _1: "⇇" }, { _0: "llcorner", _1: "⌞" }, { _0: "llhard", _1: "⥫" }, { _0: "lltri", _1: "◺" }, { _0: "lmidot", _1: "ŀ" }, { _0: "lmoust", _1: "⎰" }, { _0: "lmoustache", _1: "⎰" }, { _0: "lnE", _1: "≨" }, { _0: "lnap", _1: "⪉" }, { _0: "lnapprox", _1: "⪉" }, { _0: "lne", _1: "⪇" }, { _0: "lneq", _1: "⪇" }, { _0: "lneqq", _1: "≨" }, { _0: "lnsim", _1: "⋦" }, { _0: "loang", _1: "⟬" }, { _0: "loarr", _1: "⇽" }, { _0: "lobrk", _1: "⟦" }, { _0: "longleftarrow", _1: "⟵" }, { _0: "longleftrightarrow", _1: "⟷" }, { _0: "longmapsto", _1: "⟼" }, { _0: "longrightarrow", _1: "⟶" }, { _0: "looparrowleft", _1: "↫" }, { _0: "looparrowright", _1: "↬" }, { _0: "lopar", _1: "⦅" }, { _0: "lopf", _1: "𝕝" }, { _0: "loplus", _1: "⨭" }, { _0: "lotimes", _1: "⨴" }, { _0: "lowast", _1: "∗" }, { _0: "lowbar", _1: "_" }, { _0: "loz", _1: "◊" }, { _0: "lozenge", _1: "◊" }, { _0: "lozf", _1: "⧫" }, { _0: "lpar", _1: "(" }, { _0: "lparlt", _1: "⦓" }, { _0: "lrarr", _1: "⇆" }, { _0: "lrcorner", _1: "⌟" }, { _0: "lrhar", _1: "⇋" }, { _0: "lrhard", _1: "⥭" }, { _0: "lrm", _1: "‎" }, { _0: "lrtri", _1: "⊿" }, { _0: "lsaquo", _1: "‹" }, { _0: "lscr", _1: "𝓁" }, { _0: "lsh", _1: "↰" }, { _0: "lsim", _1: "≲" }, { _0: "lsime", _1: "⪍" }, { _0: "lsimg", _1: "⪏" }, { _0: "lsqb", _1: "[" }, { _0: "lsquo", _1: "‘" }, { _0: "lsquor", _1: "‚" }, { _0: "lstrok", _1: "ł" }, { _0: "lt", _1: "<" }, { _0: "ltcc", _1: "⪦" }, { _0: "ltcir", _1: "⩹" }, { _0: "ltdot", _1: "⋖" }, { _0: "lthree", _1: "⋋" }, { _0: "ltimes", _1: "⋉" }, { _0: "ltlarr", _1: "⥶" }, { _0: "ltquest", _1: "⩻" }, { _0: "ltrPar", _1: "⦖" }, { _0: "ltri", _1: "◃" }, { _0: "ltrie", _1: "⊴" }, { _0: "ltrif", _1: "◂" }, { _0: "lurdshar", _1: "⥊" }, { _0: "luruhar", _1: "⥦" }, { _0: "lvertneqq", _1: "≨︀" }, { _0: "lvnE", _1: "≨︀" }, { _0: "mDDot", _1: "∺" }, { _0: "macr", _1: "¯" }, { _0: "male", _1: "♂" }, { _0: "malt", _1: "✠" }, { _0: "maltese", _1: "✠" }, { _0: "map", _1: "↦" }, { _0: "mapsto", _1: "↦" }, { _0: "mapstodown", _1: "↧" }, { _0: "mapstoleft", _1: "↤" }, { _0: "mapstoup", _1: "↥" }, { _0: "marker", _1: "▮" }, { _0: "mcomma", _1: "⨩" }, { _0: "mcy", _1: "м" }, { _0: "mdash", _1: "—" }, { _0: "measuredangle", _1: "∡" }, { _0: "mfr", _1: "𝔪" }, { _0: "mho", _1: "℧" }, { _0: "micro", _1: "µ" }, { _0: "mid", _1: "∣" }, { _0: "midast", _1: "*" }, { _0: "midcir", _1: "⫰" }, { _0: "middot", _1: "·" }, { _0: "minus", _1: "−" }, { _0: "minusb", _1: "⊟" }, { _0: "minusd", _1: "∸" }, { _0: "minusdu", _1: "⨪" }, { _0: "mlcp", _1: "⫛" }, { _0: "mldr", _1: "…" }, { _0: "mnplus", _1: "∓" }, { _0: "models", _1: "⊧" }, { _0: "mopf", _1: "𝕞" }, { _0: "mp", _1: "∓" }, { _0: "mscr", _1: "𝓂" }, { _0: "mstpos", _1: "∾" }, { _0: "mu", _1: "μ" }, { _0: "multimap", _1: "⊸" }, { _0: "mumap", _1: "⊸" }, { _0: "nGg", _1: "⋙̸" }, { _0: "nGt", _1: "≫⃒" }, { _0: "nGtv", _1: "≫̸" }, { _0: "nLeftarrow", _1: "⇍" }, { _0: "nLeftrightarrow", _1: "⇎" }, { _0: "nLl", _1: "⋘̸" }, { _0: "nLt", _1: "≪⃒" }, { _0: "nLtv", _1: "≪̸" }, { _0: "nRightarrow", _1: "⇏" }, { _0: "nVDash", _1: "⊯" }, { _0: "nVdash", _1: "⊮" }, { _0: "nabla", _1: "∇" }, { _0: "nacute", _1: "ń" }, { _0: "nang", _1: "∠⃒" }, { _0: "nap", _1: "≉" }, { _0: "napE", _1: "⩰̸" }, { _0: "napid", _1: "≋̸" }, { _0: "napos", _1: "ŉ" }, { _0: "napprox", _1: "≉" }, { _0: "natur", _1: "♮" }, { _0: "natural", _1: "♮" }, { _0: "naturals", _1: "ℕ" }, { _0: "nbsp", _1: " " }, { _0: "nbump", _1: "≎̸" }, { _0: "nbumpe", _1: "≏̸" }, { _0: "ncap", _1: "⩃" }, { _0: "ncaron", _1: "ň" }, { _0: "ncedil", _1: "ņ" }, { _0: "ncong", _1: "≇" }, { _0: "ncongdot", _1: "⩭̸" }, { _0: "ncup", _1: "⩂" }, { _0: "ncy", _1: "н" }, { _0: "ndash", _1: "–" }, { _0: "ne", _1: "≠" }, { _0: "neArr", _1: "⇗" }, { _0: "nearhk", _1: "⤤" }, { _0: "nearr", _1: "↗" }, { _0: "nearrow", _1: "↗" }, { _0: "nedot", _1: "≐̸" }, { _0: "nequiv", _1: "≢" }, { _0: "nesear", _1: "⤨" }, { _0: "nesim", _1: "≂̸" }, { _0: "nexist", _1: "∄" }, { _0: "nexists", _1: "∄" }, { _0: "nfr", _1: "𝔫" }, { _0: "ngE", _1: "≧̸" }, { _0: "nge", _1: "≱" }, { _0: "ngeq", _1: "≱" }, { _0: "ngeqq", _1: "≧̸" }, { _0: "ngeqslant", _1: "⩾̸" }, { _0: "nges", _1: "⩾̸" }, { _0: "ngsim", _1: "≵" }, { _0: "ngt", _1: "≯" }, { _0: "ngtr", _1: "≯" }, { _0: "nhArr", _1: "⇎" }, { _0: "nharr", _1: "↮" }, { _0: "nhpar", _1: "⫲" }, { _0: "ni", _1: "∋" }, { _0: "nis", _1: "⋼" }, { _0: "nisd", _1: "⋺" }, { _0: "niv", _1: "∋" }, { _0: "njcy", _1: "њ" }, { _0: "nlArr", _1: "⇍" }, { _0: "nlE", _1: "≦̸" }, { _0: "nlarr", _1: "↚" }, { _0: "nldr", _1: "‥" }, { _0: "nle", _1: "≰" }, { _0: "nleftarrow", _1: "↚" }, { _0: "nleftrightarrow", _1: "↮" }, { _0: "nleq", _1: "≰" }, { _0: "nleqq", _1: "≦̸" }, { _0: "nleqslant", _1: "⩽̸" }, { _0: "nles", _1: "⩽̸" }, { _0: "nless", _1: "≮" }, { _0: "nlsim", _1: "≴" }, { _0: "nlt", _1: "≮" }, { _0: "nltri", _1: "⋪" }, { _0: "nltrie", _1: "⋬" }, { _0: "nmid", _1: "∤" }, { _0: "nopf", _1: "𝕟" }, { _0: "not", _1: "¬" }, { _0: "notin", _1: "∉" }, { _0: "notinE", _1: "⋹̸" }, { _0: "notindot", _1: "⋵̸" }, { _0: "notinva", _1: "∉" }, { _0: "notinvb", _1: "⋷" }, { _0: "notinvc", _1: "⋶" }, { _0: "notni", _1: "∌" }, { _0: "notniva", _1: "∌" }, { _0: "notnivb", _1: "⋾" }, { _0: "notnivc", _1: "⋽" }, { _0: "npar", _1: "∦" }, { _0: "nparallel", _1: "∦" }, { _0: "nparsl", _1: "⫽⃥" }, { _0: "npart", _1: "∂̸" }, { _0: "npolint", _1: "⨔" }, { _0: "npr", _1: "⊀" }, { _0: "nprcue", _1: "⋠" }, { _0: "npre", _1: "⪯̸" }, { _0: "nprec", _1: "⊀" }, { _0: "npreceq", _1: "⪯̸" }, { _0: "nrArr", _1: "⇏" }, { _0: "nrarr", _1: "↛" }, { _0: "nrarrc", _1: "⤳̸" }, { _0: "nrarrw", _1: "↝̸" }, { _0: "nrightarrow", _1: "↛" }, { _0: "nrtri", _1: "⋫" }, { _0: "nrtrie", _1: "⋭" }, { _0: "nsc", _1: "⊁" }, { _0: "nsccue", _1: "⋡" }, { _0: "nsce", _1: "⪰̸" }, { _0: "nscr", _1: "𝓃" }, { _0: "nshortmid", _1: "∤" }, { _0: "nshortparallel", _1: "∦" }, { _0: "nsim", _1: "≁" }, { _0: "nsime", _1: "≄" }, { _0: "nsimeq", _1: "≄" }, { _0: "nsmid", _1: "∤" }, { _0: "nspar", _1: "∦" }, { _0: "nsqsube", _1: "⋢" }, { _0: "nsqsupe", _1: "⋣" }, { _0: "nsub", _1: "⊄" }, { _0: "nsubE", _1: "⫅̸" }, { _0: "nsube", _1: "⊈" }, { _0: "nsubset", _1: "⊂⃒" }, { _0: "nsubseteq", _1: "⊈" }, { _0: "nsubseteqq", _1: "⫅̸" }, { _0: "nsucc", _1: "⊁" }, { _0: "nsucceq", _1: "⪰̸" }, { _0: "nsup", _1: "⊅" }, { _0: "nsupE", _1: "⫆̸" }, { _0: "nsupe", _1: "⊉" }, { _0: "nsupset", _1: "⊃⃒" }, { _0: "nsupseteq", _1: "⊉" }, { _0: "nsupseteqq", _1: "⫆̸" }, { _0: "ntgl", _1: "≹" }, { _0: "ntilde", _1: "ñ" }, { _0: "ntlg", _1: "≸" }, { _0: "ntriangleleft", _1: "⋪" }, { _0: "ntrianglelefteq", _1: "⋬" }, { _0: "ntriangleright", _1: "⋫" }, { _0: "ntrianglerighteq", _1: "⋭" }, { _0: "nu", _1: "ν" }, { _0: "num", _1: "#" }, { _0: "numero", _1: "№" }, { _0: "numsp", _1: " " }, { _0: "nvDash", _1: "⊭" }, { _0: "nvHarr", _1: "⤄" }, { _0: "nvap", _1: "≍⃒" }, { _0: "nvdash", _1: "⊬" }, { _0: "nvge", _1: "≥⃒" }, { _0: "nvgt", _1: ">⃒" }, { _0: "nvinfin", _1: "⧞" }, { _0: "nvlArr", _1: "⤂" }, { _0: "nvle", _1: "≤⃒" }, { _0: "nvlt", _1: "<⃒" }, { _0: "nvltrie", _1: "⊴⃒" }, { _0: "nvrArr", _1: "⤃" }, { _0: "nvrtrie", _1: "⊵⃒" }, { _0: "nvsim", _1: "∼⃒" }, { _0: "nwArr", _1: "⇖" }, { _0: "nwarhk", _1: "⤣" }, { _0: "nwarr", _1: "↖" }, { _0: "nwarrow", _1: "↖" }, { _0: "nwnear", _1: "⤧" }, { _0: "oS", _1: "Ⓢ" }, { _0: "oacute", _1: "ó" }, { _0: "oast", _1: "⊛" }, { _0: "ocir", _1: "⊚" }, { _0: "ocirc", _1: "ô" }, { _0: "ocy", _1: "о" }, { _0: "odash", _1: "⊝" }, { _0: "odblac", _1: "ő" }, { _0: "odiv", _1: "⨸" }, { _0: "odot", _1: "⊙" }, { _0: "odsold", _1: "⦼" }, { _0: "oelig", _1: "œ" }, { _0: "ofcir", _1: "⦿" }, { _0: "ofr", _1: "𝔬" }, { _0: "ogon", _1: "˛" }, { _0: "ograve", _1: "ò" }, { _0: "ogt", _1: "⧁" }, { _0: "ohbar", _1: "⦵" }, { _0: "ohm", _1: "Ω" }, { _0: "oint", _1: "∮" }, { _0: "olarr", _1: "↺" }, { _0: "olcir", _1: "⦾" }, { _0: "olcross", _1: "⦻" }, { _0: "oline", _1: "‾" }, { _0: "olt", _1: "⧀" }, { _0: "omacr", _1: "ō" }, { _0: "omega", _1: "ω" }, { _0: "omicron", _1: "ο" }, { _0: "omid", _1: "⦶" }, { _0: "ominus", _1: "⊖" }, { _0: "oopf", _1: "𝕠" }, { _0: "opar", _1: "⦷" }, { _0: "operp", _1: "⦹" }, { _0: "oplus", _1: "⊕" }, { _0: "or", _1: "∨" }, { _0: "orarr", _1: "↻" }, { _0: "ord", _1: "⩝" }, { _0: "order", _1: "ℴ" }, { _0: "orderof", _1: "ℴ" }, { _0: "ordf", _1: "ª" }, { _0: "ordm", _1: "º" }, { _0: "origof", _1: "⊶" }, { _0: "oror", _1: "⩖" }, { _0: "orslope", _1: "⩗" }, { _0: "orv", _1: "⩛" }, { _0: "oscr", _1: "ℴ" }, { _0: "oslash", _1: "ø" }, { _0: "osol", _1: "⊘" }, { _0: "otilde", _1: "õ" }, { _0: "otimes", _1: "⊗" }, { _0: "otimesas", _1: "⨶" }, { _0: "ouml", _1: "ö" }, { _0: "ovbar", _1: "⌽" }, { _0: "par", _1: "∥" }, { _0: "para", _1: "¶" }, { _0: "parallel", _1: "∥" }, { _0: "parsim", _1: "⫳" }, { _0: "parsl", _1: "⫽" }, { _0: "part", _1: "∂" }, { _0: "pcy", _1: "п" }, { _0: "percnt", _1: "%" }, { _0: "period", _1: "." }, { _0: "permil", _1: "‰" }, { _0: "perp", _1: "⊥" }, { _0: "pertenk", _1: "‱" }, { _0: "pfr", _1: "𝔭" }, { _0: "phi", _1: "φ" }, { _0: "phiv", _1: "ϕ" }, { _0: "phmmat", _1: "ℳ" }, { _0: "phone", _1: "☎" }, { _0: "pi", _1: "π" }, { _0: "pitchfork", _1: "⋔" }, { _0: "piv", _1: "ϖ" }, { _0: "planck", _1: "ℏ" }, { _0: "planckh", _1: "ℎ" }, { _0: "plankv", _1: "ℏ" }, { _0: "plus", _1: "+" }, { _0: "plusacir", _1: "⨣" }, { _0: "plusb", _1: "⊞" }, { _0: "pluscir", _1: "⨢" }, { _0: "plusdo", _1: "∔" }, { _0: "plusdu", _1: "⨥" }, { _0: "pluse", _1: "⩲" }, { _0: "plusmn", _1: "±" }, { _0: "plussim", _1: "⨦" }, { _0: "plustwo", _1: "⨧" }, { _0: "pm", _1: "±" }, { _0: "pointint", _1: "⨕" }, { _0: "popf", _1: "𝕡" }, { _0: "pound", _1: "£" }, { _0: "pr", _1: "≺" }, { _0: "prE", _1: "⪳" }, { _0: "prap", _1: "⪷" }, { _0: "prcue", _1: "≼" }, { _0: "pre", _1: "⪯" }, { _0: "prec", _1: "≺" }, { _0: "precapprox", _1: "⪷" }, { _0: "preccurlyeq", _1: "≼" }, { _0: "preceq", _1: "⪯" }, { _0: "precnapprox", _1: "⪹" }, { _0: "precneqq", _1: "⪵" }, { _0: "precnsim", _1: "⋨" }, { _0: "precsim", _1: "≾" }, { _0: "prime", _1: "′" }, { _0: "primes", _1: "ℙ" }, { _0: "prnE", _1: "⪵" }, { _0: "prnap", _1: "⪹" }, { _0: "prnsim", _1: "⋨" }, { _0: "prod", _1: "∏" }, { _0: "profalar", _1: "⌮" }, { _0: "profline", _1: "⌒" }, { _0: "profsurf", _1: "⌓" }, { _0: "prop", _1: "∝" }, { _0: "propto", _1: "∝" }, { _0: "prsim", _1: "≾" }, { _0: "prurel", _1: "⊰" }, { _0: "pscr", _1: "𝓅" }, { _0: "psi", _1: "ψ" }, { _0: "puncsp", _1: " " }, { _0: "qfr", _1: "𝔮" }, { _0: "qint", _1: "⨌" }, { _0: "qopf", _1: "𝕢" }, { _0: "qprime", _1: "⁗" }, { _0: "qscr", _1: "𝓆" }, { _0: "quaternions", _1: "ℍ" }, { _0: "quatint", _1: "⨖" }, { _0: "quest", _1: "?" }, { _0: "questeq", _1: "≟" }, { _0: "quot", _1: "\"" }, { _0: "rAarr", _1: "⇛" }, { _0: "rArr", _1: "⇒" }, { _0: "rAtail", _1: "⤜" }, { _0: "rBarr", _1: "⤏" }, { _0: "rHar", _1: "⥤" }, { _0: "race", _1: "∽̱" }, { _0: "racute", _1: "ŕ" }, { _0: "radic", _1: "√" }, { _0: "raemptyv", _1: "⦳" }, { _0: "rang", _1: "⟩" }, { _0: "rangd", _1: "⦒" }, { _0: "range", _1: "⦥" }, { _0: "rangle", _1: "⟩" }, { _0: "raquo", _1: "»" }, { _0: "rarr", _1: "→" }, { _0: "rarrap", _1: "⥵" }, { _0: "rarrb", _1: "⇥" }, { _0: "rarrbfs", _1: "⤠" }, { _0: "rarrc", _1: "⤳" }, { _0: "rarrfs", _1: "⤞" }, { _0: "rarrhk", _1: "↪" }, { _0: "rarrlp", _1: "↬" }, { _0: "rarrpl", _1: "⥅" }, { _0: "rarrsim", _1: "⥴" }, { _0: "rarrtl", _1: "↣" }, { _0: "rarrw", _1: "↝" }, { _0: "ratail", _1: "⤚" }, { _0: "ratio", _1: "∶" }, { _0: "rationals", _1: "ℚ" }, { _0: "rbarr", _1: "⤍" }, { _0: "rbbrk", _1: "❳" }, { _0: "rbrace", _1: "}" }, { _0: "rbrack", _1: "]" }, { _0: "rbrke", _1: "⦌" }, { _0: "rbrksld", _1: "⦎" }, { _0: "rbrkslu", _1: "⦐" }, { _0: "rcaron", _1: "ř" }, { _0: "rcedil", _1: "ŗ" }, { _0: "rceil", _1: "⌉" }, { _0: "rcub", _1: "}" }, { _0: "rcy", _1: "р" }, { _0: "rdca", _1: "⤷" }, { _0: "rdldhar", _1: "⥩" }, { _0: "rdquo", _1: "”" }, { _0: "rdquor", _1: "”" }, { _0: "rdsh", _1: "↳" }, { _0: "real", _1: "ℜ" }, { _0: "realine", _1: "ℛ" }, { _0: "realpart", _1: "ℜ" }, { _0: "reals", _1: "ℝ" }, { _0: "rect", _1: "▭" }, { _0: "reg", _1: "®" }, { _0: "rfisht", _1: "⥽" }, { _0: "rfloor", _1: "⌋" }, { _0: "rfr", _1: "𝔯" }, { _0: "rhard", _1: "⇁" }, { _0: "rharu", _1: "⇀" }, { _0: "rharul", _1: "⥬" }, { _0: "rho", _1: "ρ" }, { _0: "rhov", _1: "ϱ" }, { _0: "rightarrow", _1: "→" }, { _0: "rightarrowtail", _1: "↣" }, { _0: "rightharpoondown", _1: "⇁" }, { _0: "rightharpoonup", _1: "⇀" }, { _0: "rightleftarrows", _1: "⇄" }, { _0: "rightleftharpoons", _1: "⇌" }, { _0: "rightrightarrows", _1: "⇉" }, { _0: "rightsquigarrow", _1: "↝" }, { _0: "rightthreetimes", _1: "⋌" }, { _0: "ring", _1: "˚" }, { _0: "risingdotseq", _1: "≓" }, { _0: "rlarr", _1: "⇄" }, { _0: "rlhar", _1: "⇌" }, { _0: "rlm", _1: "‏" }, { _0: "rmoust", _1: "⎱" }, { _0: "rmoustache", _1: "⎱" }, { _0: "rnmid", _1: "⫮" }, { _0: "roang", _1: "⟭" }, { _0: "roarr", _1: "⇾" }, { _0: "robrk", _1: "⟧" }, { _0: "ropar", _1: "⦆" }, { _0: "ropf", _1: "𝕣" }, { _0: "roplus", _1: "⨮" }, { _0: "rotimes", _1: "⨵" }, { _0: "rpar", _1: ")" }, { _0: "rpargt", _1: "⦔" }, { _0: "rppolint", _1: "⨒" }, { _0: "rrarr", _1: "⇉" }, { _0: "rsaquo", _1: "›" }, { _0: "rscr", _1: "𝓇" }, { _0: "rsh", _1: "↱" }, { _0: "rsqb", _1: "]" }, { _0: "rsquo", _1: "’" }, { _0: "rsquor", _1: "’" }, { _0: "rthree", _1: "⋌" }, { _0: "rtimes", _1: "⋊" }, { _0: "rtri", _1: "▹" }, { _0: "rtrie", _1: "⊵" }, { _0: "rtrif", _1: "▸" }, { _0: "rtriltri", _1: "⧎" }, { _0: "ruluhar", _1: "⥨" }, { _0: "rx", _1: "℞" }, { _0: "sacute", _1: "ś" }, { _0: "sbquo", _1: "‚" }, { _0: "sc", _1: "≻" }, { _0: "scE", _1: "⪴" }, { _0: "scap", _1: "⪸" }, { _0: "scaron", _1: "š" }, { _0: "sccue", _1: "≽" }, { _0: "sce", _1: "⪰" }, { _0: "scedil", _1: "ş" }, { _0: "scirc", _1: "ŝ" }, { _0: "scnE", _1: "⪶" }, { _0: "scnap", _1: "⪺" }, { _0: "scnsim", _1: "⋩" }, { _0: "scpolint", _1: "⨓" }, { _0: "scsim", _1: "≿" }, { _0: "scy", _1: "с" }, { _0: "sdot", _1: "⋅" }, { _0: "sdotb", _1: "⊡" }, { _0: "sdote", _1: "⩦" }, { _0: "seArr", _1: "⇘" }, { _0: "searhk", _1: "⤥" }, { _0: "searr", _1: "↘" }, { _0: "searrow", _1: "↘" }, { _0: "sect", _1: "§" }, { _0: "semi", _1: ";" }, { _0: "seswar", _1: "⤩" }, { _0: "setminus", _1: "∖" }, { _0: "setmn", _1: "∖" }, { _0: "sext", _1: "✶" }, { _0: "sfr", _1: "𝔰" }, { _0: "sfrown", _1: "⌢" }, { _0: "sharp", _1: "♯" }, { _0: "shchcy", _1: "щ" }, { _0: "shcy", _1: "ш" }, { _0: "shortmid", _1: "∣" }, { _0: "shortparallel", _1: "∥" }, { _0: "shy", _1: "­" }, { _0: "sigma", _1: "σ" }, { _0: "sigmaf", _1: "ς" }, { _0: "sigmav", _1: "ς" }, { _0: "sim", _1: "∼" }, { _0: "simdot", _1: "⩪" }, { _0: "sime", _1: "≃" }, { _0: "simeq", _1: "≃" }, { _0: "simg", _1: "⪞" }, { _0: "simgE", _1: "⪠" }, { _0: "siml", _1: "⪝" }, { _0: "simlE", _1: "⪟" }, { _0: "simne", _1: "≆" }, { _0: "simplus", _1: "⨤" }, { _0: "simrarr", _1: "⥲" }, { _0: "slarr", _1: "←" }, { _0: "smallsetminus", _1: "∖" }, { _0: "smashp", _1: "⨳" }, { _0: "smeparsl", _1: "⧤" }, { _0: "smid", _1: "∣" }, { _0: "smile", _1: "⌣" }, { _0: "smt", _1: "⪪" }, { _0: "smte", _1: "⪬" }, { _0: "smtes", _1: "⪬︀" }, { _0: "softcy", _1: "ь" }, { _0: "sol", _1: "/" }, { _0: "solb", _1: "⧄" }, { _0: "solbar", _1: "⌿" }, { _0: "sopf", _1: "𝕤" }, { _0: "spades", _1: "♠" }, { _0: "spadesuit", _1: "♠" }, { _0: "spar", _1: "∥" }, { _0: "sqcap", _1: "⊓" }, { _0: "sqcaps", _1: "⊓︀" }, { _0: "sqcup", _1: "⊔" }, { _0: "sqcups", _1: "⊔︀" }, { _0: "sqsub", _1: "⊏" }, { _0: "sqsube", _1: "⊑" }, { _0: "sqsubset", _1: "⊏" }, { _0: "sqsubseteq", _1: "⊑" }, { _0: "sqsup", _1: "⊐" }, { _0: "sqsupe", _1: "⊒" }, { _0: "sqsupset", _1: "⊐" }, { _0: "sqsupseteq", _1: "⊒" }, { _0: "squ", _1: "□" }, { _0: "square", _1: "□" }, { _0: "squarf", _1: "▪" }, { _0: "squf", _1: "▪" }, { _0: "srarr", _1: "→" }, { _0: "sscr", _1: "𝓈" }, { _0: "ssetmn", _1: "∖" }, { _0: "ssmile", _1: "⌣" }, { _0: "sstarf", _1: "⋆" }, { _0: "star", _1: "☆" }, { _0: "starf", _1: "★" }, { _0: "straightepsilon", _1: "ϵ" }, { _0: "straightphi", _1: "ϕ" }, { _0: "strns", _1: "¯" }, { _0: "sub", _1: "⊂" }, { _0: "subE", _1: "⫅" }, { _0: "subdot", _1: "⪽" }, { _0: "sube", _1: "⊆" }, { _0: "subedot", _1: "⫃" }, { _0: "submult", _1: "⫁" }, { _0: "subnE", _1: "⫋" }, { _0: "subne", _1: "⊊" }, { _0: "subplus", _1: "⪿" }, { _0: "subrarr", _1: "⥹" }, { _0: "subset", _1: "⊂" }, { _0: "subseteq", _1: "⊆" }, { _0: "subseteqq", _1: "⫅" }, { _0: "subsetneq", _1: "⊊" }, { _0: "subsetneqq", _1: "⫋" }, { _0: "subsim", _1: "⫇" }, { _0: "subsub", _1: "⫕" }, { _0: "subsup", _1: "⫓" }, { _0: "succ", _1: "≻" }, { _0: "succapprox", _1: "⪸" }, { _0: "succcurlyeq", _1: "≽" }, { _0: "succeq", _1: "⪰" }, { _0: "succnapprox", _1: "⪺" }, { _0: "succneqq", _1: "⪶" }, { _0: "succnsim", _1: "⋩" }, { _0: "succsim", _1: "≿" }, { _0: "sum", _1: "∑" }, { _0: "sung", _1: "♪" }, { _0: "sup", _1: "⊃" }, { _0: "sup1", _1: "¹" }, { _0: "sup2", _1: "²" }, { _0: "sup3", _1: "³" }, { _0: "supE", _1: "⫆" }, { _0: "supdot", _1: "⪾" }, { _0: "supdsub", _1: "⫘" }, { _0: "supe", _1: "⊇" }, { _0: "supedot", _1: "⫄" }, { _0: "suphsol", _1: "⟉" }, { _0: "suphsub", _1: "⫗" }, { _0: "suplarr", _1: "⥻" }, { _0: "supmult", _1: "⫂" }, { _0: "supnE", _1: "⫌" }, { _0: "supne", _1: "⊋" }, { _0: "supplus", _1: "⫀" }, { _0: "supset", _1: "⊃" }, { _0: "supseteq", _1: "⊇" }, { _0: "supseteqq", _1: "⫆" }, { _0: "supsetneq", _1: "⊋" }, { _0: "supsetneqq", _1: "⫌" }, { _0: "supsim", _1: "⫈" }, { _0: "supsub", _1: "⫔" }, { _0: "supsup", _1: "⫖" }, { _0: "swArr", _1: "⇙" }, { _0: "swarhk", _1: "⤦" }, { _0: "swarr", _1: "↙" }, { _0: "swarrow", _1: "↙" }, { _0: "swnwar", _1: "⤪" }, { _0: "szlig", _1: "ß" }, { _0: "target", _1: "⌖" }, { _0: "tau", _1: "τ" }, { _0: "tbrk", _1: "⎴" }, { _0: "tcaron", _1: "ť" }, { _0: "tcedil", _1: "ţ" }, { _0: "tcy", _1: "т" }, { _0: "tdot", _1: "⃛" }, { _0: "telrec", _1: "⌕" }, { _0: "tfr", _1: "𝔱" }, { _0: "there4", _1: "∴" }, { _0: "therefore", _1: "∴" }, { _0: "theta", _1: "θ" }, { _0: "thetasym", _1: "ϑ" }, { _0: "thetav", _1: "ϑ" }, { _0: "thickapprox", _1: "≈" }, { _0: "thicksim", _1: "∼" }, { _0: "thinsp", _1: " " }, { _0: "thkap", _1: "≈" }, { _0: "thksim", _1: "∼" }, { _0: "thorn", _1: "þ" }, { _0: "tilde", _1: "˜" }, { _0: "times", _1: "×" }, { _0: "timesb", _1: "⊠" }, { _0: "timesbar", _1: "⨱" }, { _0: "timesd", _1: "⨰" }, { _0: "tint", _1: "∭" }, { _0: "toea", _1: "⤨" }, { _0: "top", _1: "⊤" }, { _0: "topbot", _1: "⌶" }, { _0: "topcir", _1: "⫱" }, { _0: "topf", _1: "𝕥" }, { _0: "topfork", _1: "⫚" }, { _0: "tosa", _1: "⤩" }, { _0: "tprime", _1: "‴" }, { _0: "trade", _1: "™" }, { _0: "triangle", _1: "▵" }, { _0: "triangledown", _1: "▿" }, { _0: "triangleleft", _1: "◃" }, { _0: "trianglelefteq", _1: "⊴" }, { _0: "triangleq", _1: "≜" }, { _0: "triangleright", _1: "▹" }, { _0: "trianglerighteq", _1: "⊵" }, { _0: "tridot", _1: "◬" }, { _0: "trie", _1: "≜" }, { _0: "triminus", _1: "⨺" }, { _0: "triplus", _1: "⨹" }, { _0: "trisb", _1: "⧍" }, { _0: "tritime", _1: "⨻" }, { _0: "trpezium", _1: "⏢" }, { _0: "tscr", _1: "𝓉" }, { _0: "tscy", _1: "ц" }, { _0: "tshcy", _1: "ћ" }, { _0: "tstrok", _1: "ŧ" }, { _0: "twixt", _1: "≬" }, { _0: "twoheadleftarrow", _1: "↞" }, { _0: "twoheadrightarrow", _1: "↠" }, { _0: "uArr", _1: "⇑" }, { _0: "uHar", _1: "⥣" }, { _0: "uacute", _1: "ú" }, { _0: "uarr", _1: "↑" }, { _0: "ubrcy", _1: "ў" }, { _0: "ubreve", _1: "ŭ" }, { _0: "ucirc", _1: "û" }, { _0: "ucy", _1: "у" }, { _0: "udarr", _1: "⇅" }, { _0: "udblac", _1: "ű" }, { _0: "udhar", _1: "⥮" }, { _0: "ufisht", _1: "⥾" }, { _0: "ufr", _1: "𝔲" }, { _0: "ugrave", _1: "ù" }, { _0: "uharl", _1: "↿" }, { _0: "uharr", _1: "↾" }, { _0: "uhblk", _1: "▀" }, { _0: "ulcorn", _1: "⌜" }, { _0: "ulcorner", _1: "⌜" }, { _0: "ulcrop", _1: "⌏" }, { _0: "ultri", _1: "◸" }, { _0: "umacr", _1: "ū" }, { _0: "uml", _1: "¨" }, { _0: "uogon", _1: "ų" }, { _0: "uopf", _1: "𝕦" }, { _0: "uparrow", _1: "↑" }, { _0: "updownarrow", _1: "↕" }, { _0: "upharpoonleft", _1: "↿" }, { _0: "upharpoonright", _1: "↾" }, { _0: "uplus", _1: "⊎" }, { _0: "upsi", _1: "υ" }, { _0: "upsih", _1: "ϒ" }, { _0: "upsilon", _1: "υ" }, { _0: "upuparrows", _1: "⇈" }, { _0: "urcorn", _1: "⌝" }, { _0: "urcorner", _1: "⌝" }, { _0: "urcrop", _1: "⌎" }, { _0: "uring", _1: "ů" }, { _0: "urtri", _1: "◹" }, { _0: "uscr", _1: "𝓊" }, { _0: "utdot", _1: "⋰" }, { _0: "utilde", _1: "ũ" }, { _0: "utri", _1: "▵" }, { _0: "utrif", _1: "▴" }, { _0: "uuarr", _1: "⇈" }, { _0: "uuml", _1: "ü" }, { _0: "uwangle", _1: "⦧" }, { _0: "vArr", _1: "⇕" }, { _0: "vBar", _1: "⫨" }, { _0: "vBarv", _1: "⫩" }, { _0: "vDash", _1: "⊨" }, { _0: "vangrt", _1: "⦜" }, { _0: "varepsilon", _1: "ϵ" }, { _0: "varkappa", _1: "ϰ" }, { _0: "varnothing", _1: "∅" }, { _0: "varphi", _1: "ϕ" }, { _0: "varpi", _1: "ϖ" }, { _0: "varpropto", _1: "∝" }, { _0: "varr", _1: "↕" }, { _0: "varrho", _1: "ϱ" }, { _0: "varsigma", _1: "ς" }, { _0: "varsubsetneq", _1: "⊊︀" }, { _0: "varsubsetneqq", _1: "⫋︀" }, { _0: "varsupsetneq", _1: "⊋︀" }, { _0: "varsupsetneqq", _1: "⫌︀" }, { _0: "vartheta", _1: "ϑ" }, { _0: "vartriangleleft", _1: "⊲" }, { _0: "vartriangleright", _1: "⊳" }, { _0: "vcy", _1: "в" }, { _0: "vdash", _1: "⊢" }, { _0: "vee", _1: "∨" }, { _0: "veebar", _1: "⊻" }, { _0: "veeeq", _1: "≚" }, { _0: "vellip", _1: "⋮" }, { _0: "verbar", _1: "|" }, { _0: "vert", _1: "|" }, { _0: "vfr", _1: "𝔳" }, { _0: "vltri", _1: "⊲" }, { _0: "vnsub", _1: "⊂⃒" }, { _0: "vnsup", _1: "⊃⃒" }, { _0: "vopf", _1: "𝕧" }, { _0: "vprop", _1: "∝" }, { _0: "vrtri", _1: "⊳" }, { _0: "vscr", _1: "𝓋" }, { _0: "vsubnE", _1: "⫋︀" }, { _0: "vsubne", _1: "⊊︀" }, { _0: "vsupnE", _1: "⫌︀" }, { _0: "vsupne", _1: "⊋︀" }, { _0: "vzigzag", _1: "⦚" }, { _0: "wcirc", _1: "ŵ" }, { _0: "wedbar", _1: "⩟" }, { _0: "wedge", _1: "∧" }, { _0: "wedgeq", _1: "≙" }, { _0: "weierp", _1: "℘" }, { _0: "wfr", _1: "𝔴" }, { _0: "wopf", _1: "𝕨" }, { _0: "wp", _1: "℘" }, { _0: "wr", _1: "≀" }, { _0: "wreath", _1: "≀" }, { _0: "wscr", _1: "𝓌" }, { _0: "xcap", _1: "⋂" }, { _0: "xcirc", _1: "◯" }, { _0: "xcup", _1: "⋃" }, { _0: "xdtri", _1: "▽" }, { _0: "xfr", _1: "𝔵" }, { _0: "xhArr", _1: "⟺" }, { _0: "xharr", _1: "⟷" }, { _0: "xi", _1: "ξ" }, { _0: "xlArr", _1: "⟸" }, { _0: "xlarr", _1: "⟵" }, { _0: "xmap", _1: "⟼" }, { _0: "xnis", _1: "⋻" }, { _0: "xodot", _1: "⨀" }, { _0: "xopf", _1: "𝕩" }, { _0: "xoplus", _1: "⨁" }, { _0: "xotime", _1: "⨂" }, { _0: "xrArr", _1: "⟹" }, { _0: "xrarr", _1: "⟶" }, { _0: "xscr", _1: "𝓍" }, { _0: "xsqcup", _1: "⨆" }, { _0: "xuplus", _1: "⨄" }, { _0: "xutri", _1: "△" }, { _0: "xvee", _1: "⋁" }, { _0: "xwedge", _1: "⋀" }, { _0: "yacute", _1: "ý" }, { _0: "yacy", _1: "я" }, { _0: "ycirc", _1: "ŷ" }, { _0: "ycy", _1: "ы" }, { _0: "yen", _1: "¥" }, { _0: "yfr", _1: "𝔶" }, { _0: "yicy", _1: "ї" }, { _0: "yopf", _1: "𝕪" }, { _0: "yscr", _1: "𝓎" }, { _0: "yucy", _1: "ю" }, { _0: "yuml", _1: "ÿ" }, { _0: "zacute", _1: "ź" }, { _0: "zcaron", _1: "ž" }, { _0: "zcy", _1: "з" }, { _0: "zdot", _1: "ż" }, { _0: "zeetrf", _1: "ℨ" }, { _0: "zeta", _1: "ζ" }, { _0: "zfr", _1: "𝔷" }, { _0: "zhcy", _1: "ж" }, { _0: "zigrarr", _1: "⇝" }, { _0: "zopf", _1: "𝕫" }, { _0: "zscr", _1: "𝓏" }, { _0: "zwj", _1: "‍" }, { _0: "zwnj", _1: "‌" }], 2125);
}
function _M0FP212yuxuan_2dfan8moonmark14lookup__entity(name) {
  const _bind = _M0FP212yuxuan_2dfan8moonmark15entity__entries();
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const entry = _bind$3[_];
      if (entry._0 === name) {
        return entry._1;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark13parse__entity(text, i) {
  const len = _M0MPC15array5Array6lengthGcE(text);
  if ((i + 1 | 0) < len && _M0MPC15array5Array2atGcE(text, i + 1 | 0) === 35) {
    const j = new _M0TPB8MutLocalGiE(i + 2 | 0);
    const hex = new _M0TPB8MutLocalGbE(false);
    if (j.val < len && (_M0MPC15array5Array2atGcE(text, j.val) === 120 || _M0MPC15array5Array2atGcE(text, j.val) === 88)) {
      hex.val = true;
      j.val = j.val + 1 | 0;
    }
    const value = new _M0TPB8MutLocalGiE(0);
    const digits = new _M0TPB8MutLocalGiE(0);
    const too_many = new _M0TPB8MutLocalGbE(false);
    while (true) {
      if (j.val < len) {
        const c = _M0MPC15array5Array2atGcE(text, j.val);
        const d = hex.val ? (c >= 48 && c <= 57 ? c - 48 | 0 : c >= 97 && c <= 102 ? (c - 97 | 0) + 10 | 0 : c >= 65 && c <= 70 ? (c - 65 | 0) + 10 | 0 : undefined) : c >= 48 && c <= 57 ? c - 48 | 0 : undefined;
        let dv;
        _L: {
          if (d === undefined) {
            break;
          } else {
            const _Some = d;
            const _dv = _Some;
            dv = _dv;
            break _L;
          }
        }
        digits.val = digits.val + 1 | 0;
        if (hex.val && digits.val > 6 || !hex.val && digits.val > 7) {
          too_many.val = true;
        } else {
          if (hex.val) {
            value.val = (Math.imul(value.val, 16) | 0) + dv | 0;
          } else {
            value.val = (Math.imul(value.val, 10) | 0) + dv | 0;
          }
        }
        j.val = j.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (too_many.val || (digits.val === 0 || (j.val >= len || _M0MPC15array5Array2atGcE(text, j.val) !== 59))) {
      return undefined;
    }
    const cp = value.val === 0 || (value.val > 1114111 || value.val >= 55296 && value.val <= 57343) ? 65533 : value.val;
    return { _0: new _M0TPB5ArrayGcE([_M0FP212yuxuan_2dfan8moonmark13int__to__char(cp)], 1), _1: j.val + 1 | 0 };
  }
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  const name = new _M0TPB5ArrayGcE([], 0);
  while (true) {
    if (j.val < len && (j.val - i | 0) <= 32) {
      const c = _M0MPC15array5Array2atGcE(text, j.val);
      if (c === 59) {
        if (_M0MPC15array5Array6lengthGcE(name) === 0) {
          return undefined;
        }
        let rep;
        _L: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark14lookup__entity(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(name));
          if (_bind === undefined) {
            return undefined;
          } else {
            const _Some = _bind;
            const _rep = _Some;
            rep = _rep;
            break _L;
          }
        }
        return { _0: _M0MPC16string6String9to__array(rep), _1: j.val + 1 | 0 };
      }
      if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c)) {
        _M0MPC15array5Array4pushGcE(name, c);
        j.val = j.val + 1 | 0;
      } else {
        return undefined;
      }
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16decode__entities(s) {
  const chars = _M0MPC16string6String9to__array(s);
  const out = new _M0TPB5ArrayGcE([], 0);
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c !== 38) {
        _M0MPC15array5Array4pushGcE(out, c);
        i.val = i.val + 1 | 0;
        continue;
      }
      let decoded;
      let after;
      _L: {
        _L$2: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark13parse__entity(chars, i.val);
          if (_bind === undefined) {
            _M0MPC15array5Array4pushGcE(out, c);
            i.val = i.val + 1 | 0;
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _decoded = _x._0;
            const _after = _x._1;
            decoded = _decoded;
            after = _after;
            break _L$2;
          }
          break _L;
        }
        const _bind = decoded.len;
        const _bind$2 = decoded.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const ch = _bind$2[_];
            _M0MPC15array5Array4pushGcE(out, ch);
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        i.val = after;
      }
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(out);
}
function _M0FP212yuxuan_2dfan8moonmark16unescape__string(s) {
  const chars = _M0MPC16string6String9to__array(s);
  const out = new _M0TPB5ArrayGcE([], 0);
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 92 && ((i.val + 1 | 0) < len && _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0)))) {
        _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
        i.val = i.val + 2 | 0;
      } else {
        _M0MPC15array5Array4pushGcE(out, c);
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark16decode__entities(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(out));
}
function _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent) {
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return undefined;
  }
  const c = _M0MPC15array5Array2atGcE(line, indent);
  if (c !== 96 && c !== 126) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((indent + n.val | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent + n.val | 0) === c) {
      n.val = n.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n.val < 3) {
    return undefined;
  }
  const info = _M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, indent + n.val | 0, _M0MPC15array5Array6lengthGcE(line)));
  if (c === 96) {
    const _bind = info.len;
    const _bind$2 = info.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const ch = _bind$2[_];
        if (ch === 96) {
          return undefined;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return { _0: c, _1: n.val, _2: _M0FP212yuxuan_2dfan8moonmark16unescape__string(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(info)) };
}
function _M0FP212yuxuan_2dfan8moonmark25can__interrupt__paragraph(line, indent) {
  if (indent > 3) {
    return false;
  }
  if (indent < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent) === 62) {
    return true;
  }
  const _bind = _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent);
  if (_bind === undefined) {
  } else {
    return true;
  }
  const _bind$2 = _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent);
  if (_bind$2 === undefined) {
  } else {
    return true;
  }
  const ht = _M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent);
  if (ht >= 1 && ht <= 6) {
    return true;
  }
  if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent)) {
    return true;
  }
  let m;
  _L: {
    const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, true);
    if (_bind$3 === undefined) {
      return false;
    } else {
      const _Some = _bind$3;
      const _m = _Some;
      m = _m;
      break _L;
    }
  }
  return m.is_ordered ? m.number === 1 : true;
}
function _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, off, col) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const c = new _M0TPB8MutLocalGiE(col);
  const i = new _M0TPB8MutLocalGiE(off);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, i.val) === 32 || _M0MPC15array5Array2atGcE(line, i.val) === 9)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) === 32) {
        _M0MPC15array5Array4pushGcE(out, 32);
        c.val = c.val + 1 | 0;
        i.val = i.val + 1 | 0;
      } else {
        if (4 === 0) {
          $panic();
        }
        const w = 4 - (c.val % 4 | 0) | 0;
        const k = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (k.val < w) {
            _M0MPC15array5Array4pushGcE(out, 32);
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        c.val = c.val + w | 0;
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(line, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark13setext__level(line, indent) {
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return 0;
  }
  const c = _M0MPC15array5Array2atGcE(line, indent);
  if (c !== 61 && c !== 45) {
    return 0;
  }
  const i = new _M0TPB8MutLocalGiE(indent);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, i.val) === c) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) !== 32 && _M0MPC15array5Array2atGcE(line, i.val) !== 9) {
        return 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return c === 61 ? 1 : 2;
}
function _M0FP212yuxuan_2dfan8moonmark15paragraph__open(lines) {
  if (_M0MPC15array5Array6lengthGUiiEE(lines) > 0 && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, _M0MPC15array5Array6lengthGUiiEE(lines) - 1 | 0))) {
    return false;
  }
  const last = new _M0TPB8MutLocalGiE(-1);
  const k = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGUiiEE(lines) - 1 | 0);
  while (true) {
    if (k.val >= 0) {
      if (!_M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, k.val))) {
        last.val = k.val;
        break;
      }
      k.val = k.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (last.val < 0) {
    return false;
  }
  return _M0FP212yuxuan_2dfan8moonmark21paragraph__open__upto(lines, last.val);
}
function _M0FP212yuxuan_2dfan8moonmark21paragraph__open__upto(lines, last) {
  let _tmp = lines;
  let _tmp$2 = last;
  while (true) {
    const lines$2 = _tmp;
    const last$2 = _tmp$2;
    const line = _M0MPC15array5Array2atGUiiEE(lines$2, last$2);
    const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
    if (indent >= 4) {
      if (last$2 === 0) {
        return false;
      }
      _tmp$2 = last$2 - 1 | 0;
      continue;
    }
    if (indent <= 3 && indent < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, indent) === 62) {
        const qlines = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
        const k = new _M0TPB8MutLocalGiE(last$2);
        while (true) {
          if (k.val >= 0) {
            const l = _M0MPC15array5Array2atGUiiEE(lines$2, k.val);
            const ind = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(l);
            if (ind <= 3 && (ind < _M0MPC15array5Array6lengthGcE(l) && _M0MPC15array5Array2atGcE(l, ind) === 62)) {
              const s = new _M0TPB8MutLocalGiE(ind + 1 | 0);
              if (s.val < _M0MPC15array5Array6lengthGcE(l) && _M0MPC15array5Array2atGcE(l, s.val) === 32) {
                s.val = s.val + 1 | 0;
              }
              _M0MPC15array5Array6insertGRP212yuxuan_2dfan8moonmark6InlineE(qlines, 0, _M0FP212yuxuan_2dfan8moonmark10sub__chars(l, s.val, _M0MPC15array5Array6lengthGcE(l)));
              k.val = k.val - 1 | 0;
            } else {
              break;
            }
            continue;
          } else {
            break;
          }
        }
        return _M0FP212yuxuan_2dfan8moonmark15paragraph__open(qlines);
      }
      const _bind = _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent);
      if (_bind === undefined) {
      } else {
        return false;
      }
      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent);
      if (_bind$2 === undefined) {
      } else {
        return false;
      }
      const ht = _M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent);
      if (ht >= 1 && ht <= 6) {
        return false;
      }
      if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent)) {
        return false;
      }
      if (_M0FP212yuxuan_2dfan8moonmark13setext__level(line, indent) > 0) {
        return false;
      }
      let m;
      _L: {
        _L$2: {
          const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, true);
          if (_bind$3 === undefined) {
          } else {
            const _Some = _bind$3;
            const _m = _Some;
            m = _m;
            break _L$2;
          }
          break _L;
        }
        const inner = _M0MPC15array5Array6lengthGcE(line) > m.content_off ? new _M0TPB5ArrayGRPB5ArrayGcEE([_M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, m.content_off, m.content_col)], 1) : new _M0TPB5ArrayGRPB5ArrayGcEE([new _M0TPB5ArrayGcE([], 0)], 1);
        return _M0FP212yuxuan_2dfan8moonmark15paragraph__open(inner);
      }
    }
    return true;
  }
}
function _M0FP212yuxuan_2dfan8moonmark18gather__blockquote(lines, i, end) {
  const qlines = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const qlazy = new _M0TPB5ArrayGbE([], 0);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
      if (indent <= 3 && (indent < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent) === 62)) {
        const after = indent + 1 | 0;
        if (after < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, after) === 32) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(qlines, _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, after + 1 | 0, after + 1 | 0));
        } else {
          if (after < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, after) === 9) {
            if (4 === 0) {
              $panic();
            }
            const chars_to_tab = 4 - (after % 4 | 0) | 0;
            if (chars_to_tab > 1) {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(qlines, _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, after, after + 1 | 0));
            } else {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(qlines, _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, after + 1 | 0, after + 1 | 0));
            }
          } else {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(qlines, _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(line, after, after));
          }
        }
        _M0MPC15array5Array4pushGbE(qlazy, false);
        j.val = j.val + 1 | 0;
      } else {
        if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
          break;
        } else {
          if (_M0FP212yuxuan_2dfan8moonmark15paragraph__open(qlines) && !_M0FP212yuxuan_2dfan8moonmark25can__interrupt__paragraph(line, indent)) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(qlines, line);
            _M0MPC15array5Array4pushGbE(qlazy, true);
            j.val = j.val + 1 | 0;
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return { _0: qlines, _1: qlazy, _2: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark13parse__fenced(lines, i, end, indent, fence_char, fence_len, info) {
  const content = new _M0TPB5ArrayGcE([], 0);
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      const li = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
      if (li <= 3) {
        const rest = _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, li, _M0MPC15array5Array6lengthGcE(line));
        const n = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (n.val < _M0MPC15array5Array6lengthGcE(rest) && _M0MPC15array5Array2atGcE(rest, n.val) === fence_char) {
            n.val = n.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (n.val >= fence_len) {
          const only_spaces = new _M0TPB8MutLocalGbE(true);
          const k = new _M0TPB8MutLocalGiE(n.val);
          while (true) {
            if (k.val < _M0MPC15array5Array6lengthGcE(rest)) {
              if (_M0MPC15array5Array2atGcE(rest, k.val) !== 32 && _M0MPC15array5Array2atGcE(rest, k.val) !== 9) {
                only_spaces.val = false;
              }
              k.val = k.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (only_spaces.val && n.val > 0) {
            j.val = j.val + 1 | 0;
            return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9CodeBlock(content, info), _1: j.val };
          }
        }
      }
      const strip = li < indent ? li : indent;
      _M0FP212yuxuan_2dfan8moonmark11push__chars(content, _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, strip, _M0MPC15array5Array6lengthGcE(line)));
      _M0MPC15array5Array4pushGcE(content, 10);
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9CodeBlock(content, info), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(chars, needle, start) {
  const n = _M0MPC16string6String9to__array(needle);
  if (_M0MPC15array5Array6lengthGcE(n) === 0) {
    return start;
  }
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if ((i.val + _M0MPC15array5Array6lengthGcE(n) | 0) <= len) {
      const ok = new _M0TPB8MutLocalGbE(true);
      const k = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (k.val < _M0MPC15array5Array6lengthGcE(n)) {
          const a = _M0MPC15array5Array2atGcE(chars, i.val + k.val | 0);
          const b = _M0MPC15array5Array2atGcE(n, k.val);
          const al = a >= 65 && a <= 90 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(a + 32 | 0) : a;
          const bl = b >= 65 && b <= 90 ? _M0FP212yuxuan_2dfan8moonmark13int__to__char(b + 32 | 0) : b;
          if (al !== bl) {
            ok.val = false;
            break;
          }
          k.val = k.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (ok.val) {
        return i.val;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark17html__block__ends(line, htype) {
  switch (htype) {
    case 1: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "</script", 0);
      if (_bind === undefined) {
        const _bind$2 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "</pre", 0);
        if (_bind$2 === undefined) {
          const _bind$3 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "</style", 0);
          if (_bind$3 === undefined) {
            const _bind$4 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "</textarea", 0);
            return !(_bind$4 === undefined);
          } else {
            return true;
          }
        } else {
          return true;
        }
      } else {
        return true;
      }
    }
    case 2: {
      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "-->", 0);
      return !(_bind$2 === undefined);
    }
    case 3: {
      const _bind$3 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "?>", 0);
      return !(_bind$3 === undefined);
    }
    case 4: {
      const found = new _M0TPB8MutLocalGbE(false);
      const _bind$4 = line.len;
      const _bind$5 = line.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind$4) {
          const c = _bind$5[_];
          if (c === 62) {
            found.val = true;
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return found.val;
    }
    case 5: {
      const _bind$6 = _M0FP212yuxuan_2dfan8moonmark18find__ignore__case(line, "]]>", 0);
      return !(_bind$6 === undefined);
    }
    default: {
      return false;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark18parse__html__block(lines, i, end, htype) {
  const content = new _M0TPB5ArrayGcE([], 0);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      _M0FP212yuxuan_2dfan8moonmark11push__chars(content, line);
      _M0MPC15array5Array4pushGcE(content, 10);
      j.val = j.val + 1 | 0;
      if (_M0FP212yuxuan_2dfan8moonmark17html__block__ends(line, htype)) {
        break;
      }
      if ((htype === 6 || htype === 7) && (j.val < end && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, j.val)))) {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9HtmlBlock(content), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark21parse__indented__code(lines, i, end) {
  const content = new _M0TPB5ArrayGcE([], 0);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
        const k = new _M0TPB8MutLocalGiE(j.val + 1 | 0);
        while (true) {
          if (k.val < end && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, k.val))) {
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (k.val < end && _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(_M0MPC15array5Array2atGUiiEE(lines, k.val)) >= 4) {
          while (true) {
            if (j.val < k.val) {
              const blank = _M0MPC15array5Array2atGUiiEE(lines, j.val);
              if (_M0MPC15array5Array6lengthGcE(blank) > 4) {
                _M0FP212yuxuan_2dfan8moonmark11push__chars(content, _M0FP212yuxuan_2dfan8moonmark10sub__chars(blank, 4, _M0MPC15array5Array6lengthGcE(blank)));
              }
              _M0MPC15array5Array4pushGcE(content, 10);
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          continue;
        }
        break;
      }
      if (_M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line) >= 4) {
        _M0FP212yuxuan_2dfan8moonmark11push__chars(content, _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, 4, _M0MPC15array5Array6lengthGcE(line)));
        _M0MPC15array5Array4pushGcE(content, 10);
        j.val = j.val + 1 | 0;
      } else {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9CodeBlock(content, ""), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark8is__lazy(lazy_lines, k) {
  let arr;
  _L: {
    if (lazy_lines === undefined) {
      return false;
    } else {
      const _Some = lazy_lines;
      const _arr = _Some;
      if (k < _M0MPC15array5Array6lengthGbE(_arr)) {
        arr = _arr;
        break _L;
      } else {
        return false;
      }
    }
  }
  return _M0MPC15array5Array2atGbE(arr, k);
}
function _M0FP212yuxuan_2dfan8moonmark16same__list__type(a, b) {
  return _M0IP016_24default__implPB2Eq10not__equalGbE(a.is_ordered, b.is_ordered) ? false : a.is_ordered ? a.delimiter === b.delimiter : a.bullet === b.bullet;
}
function _M0FP212yuxuan_2dfan8moonmark24parse__link__destination(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if (pos >= len) {
    return undefined;
  }
  if (_M0MPC15array5Array2atGcE(chars, pos) === 60) {
    const dest = new _M0TPB5ArrayGcE([], 0);
    const i = new _M0TPB8MutLocalGiE(pos + 1 | 0);
    while (true) {
      if (i.val < len) {
        const c = _M0MPC15array5Array2atGcE(chars, i.val);
        if (c === 10 || c === 60) {
          return undefined;
        }
        if (c < 32 || c === 127) {
          return undefined;
        }
        if (c === 62) {
          return { _0: _M0FP212yuxuan_2dfan8moonmark17chars__to__string(dest), _1: i.val + 1 | 0 };
        }
        if (c === 92 && ((i.val + 1 | 0) < len && _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0)))) {
          _M0MPC15array5Array4pushGcE(dest, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
          i.val = i.val + 2 | 0;
        } else {
          _M0MPC15array5Array4pushGcE(dest, c);
          i.val = i.val + 1 | 0;
        }
        continue;
      } else {
        break;
      }
    }
    return undefined;
  } else {
    const dest = new _M0TPB5ArrayGcE([], 0);
    const i = new _M0TPB8MutLocalGiE(pos);
    const depth = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < len) {
        const c = _M0MPC15array5Array2atGcE(chars, i.val);
        if (c === 32 || (c === 9 || c === 10)) {
          break;
        }
        if (c < 32 || c === 127) {
          return undefined;
        }
        if (c === 92 && ((i.val + 1 | 0) < len && _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0)))) {
          _M0MPC15array5Array4pushGcE(dest, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
          i.val = i.val + 2 | 0;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
            _M0MPC15array5Array4pushGcE(dest, c);
            i.val = i.val + 1 | 0;
          } else {
            if (c === 41) {
              if (depth.val === 0) {
                break;
              }
              depth.val = depth.val - 1 | 0;
              _M0MPC15array5Array4pushGcE(dest, c);
              i.val = i.val + 1 | 0;
            } else {
              _M0MPC15array5Array4pushGcE(dest, c);
              i.val = i.val + 1 | 0;
            }
          }
        }
        continue;
      } else {
        break;
      }
    }
    if (_M0MPC15array5Array6lengthGcE(dest) === 0 || depth.val !== 0) {
      return undefined;
    }
    return { _0: _M0FP212yuxuan_2dfan8moonmark17chars__to__string(dest), _1: i.val };
  }
}
function _M0FP212yuxuan_2dfan8moonmark18parse__link__label(chars, pos) {
  if (pos >= _M0MPC15array5Array6lengthGcE(chars) || _M0MPC15array5Array2atGcE(chars, pos) !== 91) {
    return undefined;
  }
  const label = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(pos + 1 | 0);
  const len = _M0MPC15array5Array6lengthGcE(chars);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 92 && (i.val + 1 | 0) < len) {
        _M0MPC15array5Array4pushGcE(label, c);
        _M0MPC15array5Array4pushGcE(label, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
        i.val = i.val + 2 | 0;
      } else {
        if (c === 91) {
          return undefined;
        } else {
          if (c === 93) {
            if (_M0MPC15array5Array6lengthGcE(label) > 999) {
              return undefined;
            }
            return { _0: label, _1: i.val + 1 | 0 };
          } else {
            _M0MPC15array5Array4pushGcE(label, c);
            i.val = i.val + 1 | 0;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark18parse__link__title(chars, pos) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  if (pos >= len) {
    return undefined;
  }
  const open = _M0MPC15array5Array2atGcE(chars, pos);
  let close;
  switch (open) {
    case 34: {
      close = 34;
      break;
    }
    case 39: {
      close = 39;
      break;
    }
    case 40: {
      close = 41;
      break;
    }
    default: {
      return undefined;
    }
  }
  const title = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(pos + 1 | 0);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 10) {
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        while (true) {
          if (j.val < len && (_M0MPC15array5Array2atGcE(chars, j.val) === 32 || _M0MPC15array5Array2atGcE(chars, j.val) === 9)) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (j.val < len && _M0MPC15array5Array2atGcE(chars, j.val) === 10) {
          return undefined;
        }
        _M0MPC15array5Array4pushGcE(title, c);
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === close) {
        return { _0: _M0FP212yuxuan_2dfan8moonmark17chars__to__string(title), _1: i.val + 1 | 0 };
      }
      if (open === 40 && c === 40) {
        return undefined;
      }
      if (c === 92 && ((i.val + 1 | 0) < len && _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0)))) {
        _M0MPC15array5Array4pushGcE(title, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
        i.val = i.val + 2 | 0;
      } else {
        _M0MPC15array5Array4pushGcE(title, c);
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark12skip__spaces(chars, pos) {
  const i = new _M0TPB8MutLocalGiE(pos);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, i.val) === 32 || _M0MPC15array5Array2atGcE(chars, i.val) === 9)) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return i.val;
}
function _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(chars, pos) {
  const i = new _M0TPB8MutLocalGiE(_M0FP212yuxuan_2dfan8moonmark12skip__spaces(chars, pos));
  if (i.val < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, i.val) === 10) {
    const j = _M0FP212yuxuan_2dfan8moonmark12skip__spaces(chars, i.val + 1 | 0);
    if (j < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, j) === 10) {
      return undefined;
    }
    i.val = j;
  }
  return i.val;
}
function _M0FP212yuxuan_2dfan8moonmark21parse__link__ref__def(lines, i, end) {
  const text = new _M0TPB5ArrayGcE([], 0);
  const line_starts = new _M0TPB5ArrayGiE([], 0);
  const nlines = new _M0TPB8MutLocalGiE(0);
  const l = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (l.val < end && nlines.val < 12) {
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, l.val))) {
        break;
      }
      if (nlines.val > 0) {
        _M0MPC15array5Array4pushGcE(text, 10);
      }
      _M0MPC15array5Array4pushGiE(line_starts, _M0MPC15array5Array6lengthGcE(text));
      _M0FP212yuxuan_2dfan8moonmark11push__chars(text, _M0MPC15array5Array2atGUiiEE(lines, l.val));
      nlines.val = nlines.val + 1 | 0;
      l.val = l.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGcE(text) === 0) {
    return undefined;
  }
  const pos = new _M0TPB8MutLocalGiE(0);
  const spaces = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (pos.val < _M0MPC15array5Array6lengthGcE(text) && (_M0MPC15array5Array2atGcE(text, pos.val) === 32 && spaces.val < 4)) {
      spaces.val = spaces.val + 1 | 0;
      pos.val = pos.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (spaces.val >= 4) {
    return undefined;
  }
  const label_res = _M0FP212yuxuan_2dfan8moonmark18parse__link__label(text, pos.val);
  let label;
  let after_label;
  _L: {
    let _bind;
    if (label_res === undefined) {
      return undefined;
    } else {
      const _Some = label_res;
      const _r = _Some;
      _bind = _r;
    }
    const _label = _bind._0;
    const _after_label = _bind._1;
    label = _label;
    after_label = _after_label;
    break _L;
  }
  if (_M0MPC15array5Array6lengthGcE(_M0FP212yuxuan_2dfan8moonmark16normalize__label(label)) === 0) {
    return undefined;
  }
  if (after_label >= _M0MPC15array5Array6lengthGcE(text) || _M0MPC15array5Array2atGcE(text, after_label) !== 58) {
    return undefined;
  }
  const p = new _M0TPB8MutLocalGiE(after_label + 1 | 0);
  let np;
  _L$2: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(text, p.val);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _np = _Some;
      np = _np;
      break _L$2;
    }
  }
  p.val = np;
  const dest_res = _M0FP212yuxuan_2dfan8moonmark24parse__link__destination(text, p.val);
  let dest;
  let after_dest;
  _L$3: {
    let _bind;
    if (dest_res === undefined) {
      return undefined;
    } else {
      const _Some = dest_res;
      const _r = _Some;
      _bind = _r;
    }
    const _dest = _bind._0;
    const _after_dest = _bind._1;
    dest = _dest;
    after_dest = _after_dest;
    break _L$3;
  }
  p.val = after_dest;
  const beforetitle = after_dest;
  const title = new _M0TPB8MutLocalGsE("");
  const after_title = new _M0TPB8MutLocalGiE(after_dest);
  let np$2;
  _L$4: {
    _L$5: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(text, after_dest);
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _np = _Some;
        if (_np > beforetitle) {
          np$2 = _np;
          break _L$5;
        }
      }
      break _L$4;
    }
    if (np$2 < _M0MPC15array5Array6lengthGcE(text) && (_M0MPC15array5Array2atGcE(text, np$2) === 34 || (_M0MPC15array5Array2atGcE(text, np$2) === 39 || _M0MPC15array5Array2atGcE(text, np$2) === 40))) {
      let t;
      let at;
      _L$6: {
        _L$7: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark18parse__link__title(text, np$2);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _t = _x._0;
            const _at = _x._1;
            t = _t;
            at = _at;
            break _L$7;
          }
          break _L$6;
        }
        title.val = t;
        after_title.val = at;
      }
    }
  }
  const end_pos = new _M0TPB8MutLocalGiE(after_title.val);
  const final_title = new _M0TPB8MutLocalGsE(title.val);
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(title.val, "")) {
    const q = _M0FP212yuxuan_2dfan8moonmark12skip__spaces(text, after_title.val);
    if (q < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, q) !== 10) {
      final_title.val = "";
      end_pos.val = beforetitle;
    }
  }
  const q = _M0FP212yuxuan_2dfan8moonmark12skip__spaces(text, end_pos.val);
  if (q < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, q) !== 10) {
    return undefined;
  }
  const consumed = new _M0TPB8MutLocalGiE(1);
  const idx = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (idx.val < _M0MPC15array5Array6lengthGiE(line_starts)) {
      if (_M0MPC15array5Array2atGiE(line_starts, idx.val) <= q) {
        consumed.val = idx.val + 1 | 0;
      }
      idx.val = idx.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ((i + consumed.val | 0) > end) {
    return undefined;
  }
  return { _0: label, _1: _M0FP212yuxuan_2dfan8moonmark16decode__entities(dest), _2: _M0FP212yuxuan_2dfan8moonmark16decode__entities(final_title.val), _3: consumed.val };
}
function _M0FP212yuxuan_2dfan8moonmark20find__double__dollar(line, from) {
  const k = new _M0TPB8MutLocalGiE(from);
  while (true) {
    if ((k.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, k.val) === 36 && _M0MPC15array5Array2atGcE(line, k.val + 1 | 0) === 36) {
        return k.val;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return -1;
}
function _M0FP212yuxuan_2dfan8moonmark22is__math__block__start(line, indent) {
  if (indent > 3 || (indent + 1 | 0) >= _M0MPC15array5Array6lengthGcE(line)) {
    return false;
  }
  return _M0MPC15array5Array2atGcE(line, indent) === 36 && _M0MPC15array5Array2atGcE(line, indent + 1 | 0) === 36;
}
function _M0FP212yuxuan_2dfan8moonmark15trim__ws__chars(chars) {
  const s = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (s.val < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, s.val) === 32 || (_M0MPC15array5Array2atGcE(chars, s.val) === 9 || (_M0MPC15array5Array2atGcE(chars, s.val) === 10 || _M0MPC15array5Array2atGcE(chars, s.val) === 13)))) {
      s.val = s.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const e = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(chars));
  while (true) {
    if (e.val > s.val && (_M0MPC15array5Array2atGcE(chars, e.val - 1 | 0) === 32 || (_M0MPC15array5Array2atGcE(chars, e.val - 1 | 0) === 9 || (_M0MPC15array5Array2atGcE(chars, e.val - 1 | 0) === 10 || _M0MPC15array5Array2atGcE(chars, e.val - 1 | 0) === 13)))) {
      e.val = e.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, s.val, e.val);
}
function _M0FP212yuxuan_2dfan8moonmark16try__math__block(lines, i, end, indent) {
  if (!_M0FP212yuxuan_2dfan8moonmark22is__math__block__start(_M0MPC15array5Array2atGUiiEE(lines, i), indent)) {
    return undefined;
  }
  const first = _M0MPC15array5Array2atGUiiEE(lines, i);
  const close = _M0FP212yuxuan_2dfan8moonmark20find__double__dollar(first, indent + 2 | 0);
  if (close >= 0) {
    const raw = _M0FP212yuxuan_2dfan8moonmark10sub__chars(first, indent + 2 | 0, close);
    if (_M0MPC15array5Array6lengthGcE(raw) > 0 && (_M0MPC15array5Array2atGcE(raw, 0) === 32 || (_M0MPC15array5Array2atGcE(raw, 0) === 9 || (_M0MPC15array5Array2atGcE(raw, _M0MPC15array5Array6lengthGcE(raw) - 1 | 0) === 32 || _M0MPC15array5Array2atGcE(raw, _M0MPC15array5Array6lengthGcE(raw) - 1 | 0) === 9)))) {
      return undefined;
    }
    const content = _M0FP212yuxuan_2dfan8moonmark15trim__ws__chars(raw);
    if (_M0MPC15array5Array6lengthGcE(content) === 0) {
      return undefined;
    }
    return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9MathBlock(content), _1: i + 1 | 0 };
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(first, indent + 2 | 0, _M0MPC15array5Array6lengthGcE(first)))));
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      const c = _M0FP212yuxuan_2dfan8moonmark20find__double__dollar(line, 0);
      if (c >= 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
        _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, 0, c))));
        const content = _M0FP212yuxuan_2dfan8moonmark15trim__ws__chars(_M0MPC16string6String9to__array(_M0MPB13StringBuilder10to__string(sb)));
        if (_M0MPC15array5Array6lengthGcE(content) === 0) {
          return undefined;
        }
        return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9MathBlock(content), _1: j.val + 1 | 0 };
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(line));
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16delimiter__align(cell) {
  const t = _M0FP212yuxuan_2dfan8moonmark11trim__chars(cell);
  const left_colon = new _M0TPB8MutLocalGbE(false);
  const right_colon = new _M0TPB8MutLocalGbE(false);
  const s = new _M0TPB8MutLocalGiE(0);
  const e = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(t));
  if (e.val > 0 && _M0MPC15array5Array2atGcE(t, 0) === 58) {
    left_colon.val = true;
    s.val = 1;
  }
  if (e.val > s.val && _M0MPC15array5Array2atGcE(t, e.val - 1 | 0) === 58) {
    right_colon.val = true;
    e.val = e.val - 1 | 0;
  }
  if ((e.val - s.val | 0) < 1) {
    return undefined;
  }
  const k = new _M0TPB8MutLocalGiE(s.val);
  while (true) {
    if (k.val < e.val) {
      if (_M0MPC15array5Array2atGcE(t, k.val) !== 45) {
        return undefined;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return left_colon.val && right_colon.val ? 2 : left_colon.val ? 1 : right_colon.val ? 3 : 0;
}
function _M0FP212yuxuan_2dfan8moonmark15line__has__pipe(line) {
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) === 92 && (i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line)) {
        i.val = i.val + 2 | 0;
      } else {
        if (_M0MPC15array5Array2atGcE(line, i.val) === 124) {
          return true;
        } else {
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark19split__table__cells(line) {
  const cells = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const cur = new _M0TPB8MutLocalGRPB5ArrayGcEE(new _M0TPB5ArrayGcE([], 0));
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      const c = _M0MPC15array5Array2atGcE(line, i.val);
      if (c === 92 && ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, i.val + 1 | 0) === 124)) {
        _M0MPC15array5Array4pushGcE(cur.val, 124);
        i.val = i.val + 2 | 0;
      } else {
        if (c === 124) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(cells, cur.val);
          cur.val = new _M0TPB5ArrayGcE([], 0);
          i.val = i.val + 1 | 0;
        } else {
          _M0MPC15array5Array4pushGcE(cur.val, c);
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(cells, cur.val);
  const trimmed = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const _bind = cells.len;
  const _bind$2 = cells.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const cell = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(trimmed, _M0FP212yuxuan_2dfan8moonmark11trim__chars(cell));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const start = new _M0TPB8MutLocalGiE(0);
  const end = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGUiiEE(trimmed));
  if (end.val > 0 && _M0MPC15array5Array6lengthGcE(_M0MPC15array5Array2atGUiiEE(trimmed, 0)) === 0) {
    start.val = 1;
  }
  if (end.val > start.val && _M0MPC15array5Array6lengthGcE(_M0MPC15array5Array2atGUiiEE(trimmed, end.val - 1 | 0)) === 0) {
    end.val = end.val - 1 | 0;
  }
  const out = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const k = new _M0TPB8MutLocalGiE(start.val);
  while (true) {
    if (k.val < end.val) {
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, _M0MPC15array5Array2atGUiiEE(trimmed, k.val));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark10try__table(lines, i, end) {
  if ((i + 1 | 0) >= end) {
    return undefined;
  }
  const header_line = _M0MPC15array5Array2atGUiiEE(lines, i);
  const delim_line = _M0MPC15array5Array2atGUiiEE(lines, i + 1 | 0);
  if (_M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(header_line) > 3 || _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(delim_line) > 3) {
    return undefined;
  }
  if (!_M0FP212yuxuan_2dfan8moonmark15line__has__pipe(header_line) || !_M0FP212yuxuan_2dfan8moonmark15line__has__pipe(delim_line)) {
    return undefined;
  }
  const header = _M0FP212yuxuan_2dfan8moonmark19split__table__cells(header_line);
  if (_M0MPC15array5Array6lengthGUiiEE(header) === 0) {
    return undefined;
  }
  const delim_cells = _M0FP212yuxuan_2dfan8moonmark19split__table__cells(delim_line);
  if (_M0MPC15array5Array6lengthGUiiEE(delim_cells) !== _M0MPC15array5Array6lengthGUiiEE(header)) {
    return undefined;
  }
  const aligns = new _M0TPB5ArrayGiE([], 0);
  const _bind = delim_cells.len;
  const _bind$2 = delim_cells.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const cell = _bind$2[_];
      let a;
      _L: {
        const _bind$3 = _M0FP212yuxuan_2dfan8moonmark16delimiter__align(cell);
        if (_bind$3 === undefined) {
          return undefined;
        } else {
          const _Some = _bind$3;
          const _a = _Some;
          a = _a;
          break _L;
        }
      }
      _M0MPC15array5Array4pushGiE(aligns, a);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const rows = new _M0TPB5ArrayGRPB5ArrayGRPB5ArrayGcEEE([], 0);
  const j = new _M0TPB8MutLocalGiE(i + 2 | 0);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line) || _M0FP212yuxuan_2dfan8moonmark25can__interrupt__paragraph(line, _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line))) {
        break;
      }
      const cells = _M0FP212yuxuan_2dfan8moonmark19split__table__cells(line);
      while (true) {
        if (_M0MPC15array5Array6lengthGUiiEE(cells) < _M0MPC15array5Array6lengthGUiiEE(header)) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(cells, new _M0TPB5ArrayGcE([], 0));
          continue;
        } else {
          break;
        }
      }
      const row = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
      const k = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (k.val < _M0MPC15array5Array6lengthGUiiEE(header)) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(row, _M0MPC15array5Array2atGUiiEE(cells, k.val));
          k.val = k.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(rows, row);
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block5Table(header, aligns, rows), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark16parse__paragraph(lines, i, end, refs, lazy_lines, opts) {
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val >= end) {
      break;
    }
    let title;
    let label;
    let dest;
    let consumed;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark21parse__link__ref__def(lines, j.val, end);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _x = _Some;
        const _label = _x._0;
        const _dest = _x._1;
        const _title = _x._2;
        const _consumed = _x._3;
        title = _title;
        label = _label;
        dest = _dest;
        consumed = _consumed;
        break _L;
      }
    }
    const key = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(label));
    if (!_M0MPB3Map8containsGsRP212yuxuan_2dfan8moonmark7LinkRefE(refs, key)) {
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark7LinkRefE(refs, key, new _M0TP212yuxuan_2dfan8moonmark7LinkRef(dest, title));
    }
    j.val = j.val + consumed | 0;
    continue;
  }
  if (j.val >= end || _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, j.val))) {
    return { _0: undefined, _1: j.val };
  }
  const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(_M0MPC15array5Array2atGUiiEE(lines, j.val));
  if (indent <= 3) {
    const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
    if (indent < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent) === 62) {
      return { _0: undefined, _1: j.val };
    }
    const _bind = _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent);
    if (_bind === undefined) {
    } else {
      return { _0: undefined, _1: j.val };
    }
    const _bind$2 = _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent);
    if (_bind$2 === undefined) {
    } else {
      return { _0: undefined, _1: j.val };
    }
    if (_M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent) > 0) {
      return { _0: undefined, _1: j.val };
    }
    if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent)) {
      return { _0: undefined, _1: j.val };
    }
    const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, false);
    if (_bind$3 === undefined) {
    } else {
      return { _0: undefined, _1: j.val };
    }
    if (opts.math) {
      const _bind$4 = _M0FP212yuxuan_2dfan8moonmark16try__math__block(lines, j.val, end, indent);
      if (_bind$4 === undefined) {
      } else {
        return { _0: undefined, _1: j.val };
      }
    }
  }
  if (indent >= 4) {
    return { _0: undefined, _1: j.val };
  }
  const content = new _M0TPB5ArrayGcE([], 0);
  _M0FP212yuxuan_2dfan8moonmark11push__chars(content, _M0FP212yuxuan_2dfan8moonmark18trim__start__chars(_M0MPC15array5Array2atGUiiEE(lines, j.val)));
  const k = new _M0TPB8MutLocalGiE(j.val + 1 | 0);
  while (true) {
    if (k.val < end) {
      const next = _M0MPC15array5Array2atGUiiEE(lines, k.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(next)) {
        break;
      }
      const nindent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(next);
      const level = _M0FP212yuxuan_2dfan8moonmark8is__lazy(lazy_lines, k.val) ? 0 : _M0FP212yuxuan_2dfan8moonmark13setext__level(next, nindent);
      if (level > 0) {
        return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block7Heading(level, _M0FP212yuxuan_2dfan8moonmark16trim__end__chars(content)), _1: k.val + 1 | 0 };
      }
      if (_M0FP212yuxuan_2dfan8moonmark25can__interrupt__paragraph(next, nindent)) {
        break;
      }
      if (opts.tables) {
        const _bind = _M0FP212yuxuan_2dfan8moonmark10try__table(lines, k.val, end);
        if (_bind === undefined) {
        } else {
          break;
        }
      }
      if (opts.math) {
        const _bind = _M0FP212yuxuan_2dfan8moonmark16try__math__block(lines, k.val, end, nindent);
        if (_bind === undefined) {
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGcE(content, 10);
      _M0FP212yuxuan_2dfan8moonmark11push__chars(content, _M0FP212yuxuan_2dfan8moonmark18trim__start__chars(next));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block9Paragraph(_M0FP212yuxuan_2dfan8moonmark16trim__end__chars(content)), _1: k.val };
}
function _M0FP212yuxuan_2dfan8moonmark20is__definition__line(line, indent) {
  if (indent > 3 || (indent >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, indent) !== 58)) {
    return undefined;
  }
  const after = indent + 1 | 0;
  if (after < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, after) !== 32 && _M0MPC15array5Array2atGcE(line, after) !== 9)) {
    return undefined;
  }
  const start = after < _M0MPC15array5Array6lengthGcE(line) ? after + 1 | 0 : after;
  return _M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, start, _M0MPC15array5Array6lengthGcE(line)));
}
function _M0FP212yuxuan_2dfan8moonmark16join__def__lines(lines) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      if (i.val > 0) {
        _M0MPC15array5Array4pushGcE(out, 10);
      }
      _M0FP212yuxuan_2dfan8moonmark11push__chars(out, _M0MPC15array5Array2atGUiiEE(lines, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark22looks__like__link__ref(line, indent) {
  if (indent >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, indent) !== 91) {
    return false;
  }
  const i = new _M0TPB8MutLocalGiE(indent + 1 | 0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) === 93 && ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, i.val + 1 | 0) === 58)) {
        return true;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark20starts__other__block(line, indent) {
  const _bind = _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent);
  if (_bind === undefined) {
  } else {
    return true;
  }
  if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent)) {
    return true;
  }
  if (_M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent) > 0) {
    return true;
  }
  const _bind$2 = _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent);
  if (_bind$2 === undefined) {
  } else {
    return true;
  }
  const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, false);
  if (_bind$3 === undefined) {
  } else {
    return true;
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark21try__definition__list(lines, i, end) {
  const line = _M0MPC15array5Array2atGUiiEE(lines, i);
  const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
  if (indent > 3 || _M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
    return undefined;
  }
  if (_M0MPC15array5Array2atGcE(line, indent) === 58 || _M0FP212yuxuan_2dfan8moonmark22looks__like__link__ref(line, indent)) {
    return undefined;
  }
  if (_M0FP212yuxuan_2dfan8moonmark20starts__other__block(line, indent)) {
    return undefined;
  }
  const terms = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < end) {
      const l = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(l)) {
        return undefined;
      }
      const _bind = _M0FP212yuxuan_2dfan8moonmark20is__definition__line(l, _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(l));
      if (_bind === undefined) {
      } else {
        break;
      }
      if (_M0FP212yuxuan_2dfan8moonmark20starts__other__block(l, _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(l)) || _M0FP212yuxuan_2dfan8moonmark22looks__like__link__ref(l, _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(l))) {
        return undefined;
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(terms, _M0FP212yuxuan_2dfan8moonmark11trim__chars(l));
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const defs = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  while (true) {
    if (j.val < end) {
      let content;
      _L: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark20is__definition__line(_M0MPC15array5Array2atGUiiEE(lines, j.val), _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(_M0MPC15array5Array2atGUiiEE(lines, j.val)));
        if (_bind === undefined) {
          break;
        } else {
          const _Some = _bind;
          const _content = _Some;
          content = _content;
          break _L;
        }
      }
      const def_lines = new _M0TPB5ArrayGRPB5ArrayGcEE([content], 1);
      j.val = j.val + 1 | 0;
      while (true) {
        if (j.val < end) {
          const l = _M0MPC15array5Array2atGUiiEE(lines, j.val);
          if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(l)) {
            break;
          }
          const ind = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(l);
          if (ind >= 2) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(def_lines, _M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0FP212yuxuan_2dfan8moonmark10sub__chars(l, 2, _M0MPC15array5Array6lengthGcE(l))));
            j.val = j.val + 1 | 0;
          } else {
            break;
          }
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(defs, _M0FP212yuxuan_2dfan8moonmark16join__def__lines(def_lines));
      if (j.val < end && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, j.val))) {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGUiiEE(defs) === 0) {
    return undefined;
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block14DefinitionList(terms, defs), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark28parse__blocks__with__options(lines, start, end, refs, lazy_lines, opts) {
  const blocks = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE([], 0);
  const had_blank_between = new _M0TPB8MutLocalGbE(false);
  const prev_end = new _M0TPB8MutLocalGiE(start);
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if (i.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, i.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
        i.val = i.val + 1 | 0;
        continue;
      }
      if (_M0MPC15array5Array6lengthGUiiEE(blocks) > 0 && i.val > prev_end.val) {
        had_blank_between.val = true;
      }
      const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
      if (indent <= 3 && (indent < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, indent) === 62)) {
        const res = _M0FP212yuxuan_2dfan8moonmark18gather__blockquote(lines, i.val, end);
        let inner;
        _L: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark28parse__blocks__with__options(res._0, 0, _M0MPC15array5Array6lengthGUiiEE(res._0), refs, res._1, opts);
          const _inner = _bind._0;
          inner = _inner;
          break _L;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, new _M0DTP212yuxuan_2dfan8moonmark5Block10BlockQuote(inner));
        i.val = res._2;
        prev_end.val = i.val;
        continue;
      }
      let level;
      let content;
      _L: {
        _L$2: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark8try__atx(line, indent);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _level = _x._0;
            const _content = _x._1;
            level = _level;
            content = _content;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, new _M0DTP212yuxuan_2dfan8moonmark5Block7Heading(level, content));
        i.val = i.val + 1 | 0;
        prev_end.val = i.val;
        continue;
      }
      let fence_len;
      let fence_char;
      let info;
      _L$2: {
        _L$3: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark11try__fenced(line, indent);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _fence_char = _x._0;
            const _fence_len = _x._1;
            const _info = _x._2;
            fence_len = _fence_len;
            fence_char = _fence_char;
            info = _info;
            break _L$3;
          }
          break _L$2;
        }
        const res = _M0FP212yuxuan_2dfan8moonmark13parse__fenced(lines, i.val, end, indent, fence_char, fence_len, info);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, res._0);
        i.val = res._1;
        prev_end.val = i.val;
        continue;
      }
      const ht = _M0FP212yuxuan_2dfan8moonmark17html__block__type(line, indent);
      if (ht > 0) {
        const res = _M0FP212yuxuan_2dfan8moonmark18parse__html__block(lines, i.val, end, ht);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, res._0);
        i.val = res._1;
        prev_end.val = i.val;
        continue;
      }
      if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(line, indent)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, _M0DTP212yuxuan_2dfan8moonmark5Block13ThematicBreak__);
        i.val = i.val + 1 | 0;
        prev_end.val = i.val;
        continue;
      }
      let marker;
      _L$3: {
        _L$4: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, false);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _marker = _Some;
            marker = _marker;
            break _L$4;
          }
          break _L$3;
        }
        const res = _M0FP212yuxuan_2dfan8moonmark11parse__list(lines, i.val, end, marker, refs, lazy_lines, opts);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, res._0);
        i.val = res._1;
        prev_end.val = i.val;
        continue;
      }
      if (opts.tables) {
        let table;
        let next_i;
        _L$4: {
          _L$5: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark10try__table(lines, i.val, end);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _table = _x._0;
              const _next_i = _x._1;
              table = _table;
              next_i = _next_i;
              break _L$5;
            }
            break _L$4;
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, table);
          i.val = next_i;
          prev_end.val = i.val;
          continue;
        }
      }
      if (opts.definition_lists) {
        let dl;
        let next_i;
        _L$4: {
          _L$5: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark21try__definition__list(lines, i.val, end);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _dl = _x._0;
              const _next_i = _x._1;
              dl = _dl;
              next_i = _next_i;
              break _L$5;
            }
            break _L$4;
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, dl);
          i.val = next_i;
          prev_end.val = i.val;
          continue;
        }
      }
      if (opts.math) {
        let math_block;
        let next_i;
        _L$4: {
          _L$5: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark16try__math__block(lines, i.val, end, indent);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _math_block = _x._0;
              const _next_i = _x._1;
              math_block = _math_block;
              next_i = _next_i;
              break _L$5;
            }
            break _L$4;
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, math_block);
          i.val = next_i;
          prev_end.val = i.val;
          continue;
        }
      }
      if (indent >= 4) {
        const res = _M0FP212yuxuan_2dfan8moonmark21parse__indented__code(lines, i.val, end);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, res._0);
        i.val = res._1;
        prev_end.val = i.val;
        continue;
      }
      const res = _M0FP212yuxuan_2dfan8moonmark16parse__paragraph(lines, i.val, end, refs, lazy_lines, opts);
      let b;
      _L$4: {
        _L$5: {
          const _bind = res._0;
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _b = _Some;
            b = _b;
            break _L$5;
          }
          break _L$4;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, b);
      }
      i.val = res._1;
      prev_end.val = i.val;
      continue;
    } else {
      break;
    }
  }
  return { _0: blocks, _1: had_blank_between.val };
}
function _M0FP212yuxuan_2dfan8moonmark11parse__list(lines, i, end, first_marker, refs, lazy_lines, opts) {
  const items = new _M0TPB5ArrayGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE([], 0);
  const loose = new _M0TPB8MutLocalGbE(false);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < end) {
      const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(_M0MPC15array5Array2atGUiiEE(lines, j.val));
      let marker;
      const _bind = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(_M0MPC15array5Array2atGUiiEE(lines, j.val), indent, false);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _m = _Some;
        marker = _m;
      }
      const content_indent = indent + marker.content_offset | 0;
      const res = _M0FP212yuxuan_2dfan8moonmark17parse__list__item(lines, j.val, end, content_indent, marker, refs, lazy_lines, opts);
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(items, res._0);
      if (res._2) {
        loose.val = true;
      }
      j.val = res._1;
      const blank_start = j.val;
      const skipped_blank = new _M0TPB8MutLocalGbE(false);
      while (true) {
        if (j.val < end && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, j.val))) {
          skipped_blank.val = true;
          j.val = j.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (j.val >= end) {
        break;
      }
      const nindent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(_M0MPC15array5Array2atGUiiEE(lines, j.val));
      if (_M0FP212yuxuan_2dfan8moonmark19is__thematic__break(_M0MPC15array5Array2atGUiiEE(lines, j.val), nindent)) {
        j.val = blank_start;
        break;
      }
      _L: {
        let m;
        _L$2: {
          const _bind$2 = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(_M0MPC15array5Array2atGUiiEE(lines, j.val), nindent, false);
          if (_bind$2 === undefined) {
            break _L;
          } else {
            const _Some = _bind$2;
            const _m = _Some;
            if (_M0FP212yuxuan_2dfan8moonmark16same__list__type(_m, first_marker)) {
              m = _m;
              break _L$2;
            } else {
              break _L;
            }
          }
        }
        if (skipped_blank.val) {
          loose.val = true;
        }
        continue;
      }
      j.val = blank_start;
      break;
    } else {
      break;
    }
  }
  return { _0: new _M0DTP212yuxuan_2dfan8moonmark5Block4List(first_marker.is_ordered, first_marker.number, items, loose.val), _1: j.val };
}
function _M0FP212yuxuan_2dfan8moonmark17parse__list__item(lines, i, end, content_indent, marker, refs, lazy_lines, opts) {
  const first = _M0MPC15array5Array2atGUiiEE(lines, i);
  const item_lines = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const item_lazy = new _M0TPB5ArrayGbE([], 0);
  if (_M0MPC15array5Array6lengthGcE(first) > marker.content_off) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(item_lines, _M0FP212yuxuan_2dfan8moonmark19expand__leading__ws(first, marker.content_off, marker.content_col));
  } else {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(item_lines, new _M0TPB5ArrayGcE([], 0));
  }
  _M0MPC15array5Array4pushGbE(item_lazy, false);
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  while (true) {
    if (j.val < end) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
        const k = new _M0TPB8MutLocalGiE(j.val + 1 | 0);
        while (true) {
          if (k.val < end && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, k.val))) {
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (k.val >= end) {
          break;
        }
        const nline = _M0MPC15array5Array2atGUiiEE(lines, k.val);
        const nindent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(nline);
        const hc = new _M0TPB8MutLocalGbE(false);
        const _bind = item_lines.len;
        const _bind$2 = item_lines.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const l = _bind$2[_];
            if (!_M0FP212yuxuan_2dfan8moonmark15is__blank__line(l)) {
              hc.val = true;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const has_content = hc.val;
        if (has_content && nindent >= content_indent) {
          while (true) {
            if (j.val < k.val) {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(item_lines, new _M0TPB5ArrayGcE([], 0));
              _M0MPC15array5Array4pushGbE(item_lazy, false);
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          continue;
        }
        break;
      }
      const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
      if (indent >= content_indent) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(item_lines, _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, content_indent, _M0MPC15array5Array6lengthGcE(line)));
        _M0MPC15array5Array4pushGbE(item_lazy, _M0FP212yuxuan_2dfan8moonmark8is__lazy(lazy_lines, j.val));
        j.val = j.val + 1 | 0;
        continue;
      }
      const _bind = _M0FP212yuxuan_2dfan8moonmark19parse__list__marker(line, indent, false);
      if (_bind === undefined) {
      } else {
        break;
      }
      if (_M0FP212yuxuan_2dfan8moonmark15paragraph__open(item_lines) && !_M0FP212yuxuan_2dfan8moonmark25can__interrupt__paragraph(line, indent)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(item_lines, line);
        _M0MPC15array5Array4pushGbE(item_lazy, true);
        j.val = j.val + 1 | 0;
        continue;
      }
      break;
    } else {
      break;
    }
  }
  while (true) {
    if (_M0MPC15array5Array6lengthGUiiEE(item_lines) > 0 && _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(item_lines, _M0MPC15array5Array6lengthGUiiEE(item_lines) - 1 | 0))) {
      _M0MPC15array5Array3popGRPC14json10WriteFrameE(item_lines);
      _M0MPC15array5Array3popGbE(item_lazy);
      continue;
    } else {
      break;
    }
  }
  let blocks;
  let blank_between;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark28parse__blocks__with__options(item_lines, 0, _M0MPC15array5Array6lengthGUiiEE(item_lines), refs, item_lazy, opts);
    const _blocks = _bind._0;
    const _blank_between = _bind._1;
    blocks = _blocks;
    blank_between = _blank_between;
    break _L;
  }
  return { _0: blocks, _1: j.val, _2: blank_between };
}
function _M0FP212yuxuan_2dfan8moonmark12split__lines(input) {
  const chars = _M0MPC16string6String9to__array(input);
  const start = new _M0TPB8MutLocalGiE(0);
  if (_M0MPC15array5Array6lengthGcE(chars) > 0 && _M0MPC15array5Array2atGcE(chars, 0) === 65279) {
    start.val = 1;
  }
  const lines = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const line = new _M0TPB8MutLocalGRPB5ArrayGcEE(new _M0TPB5ArrayGcE([], 0));
  const col = new _M0TPB8MutLocalGiE(0);
  const leading = new _M0TPB8MutLocalGbE(true);
  const i = new _M0TPB8MutLocalGiE(start.val);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 10) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(lines, line.val);
        line.val = new _M0TPB5ArrayGcE([], 0);
        col.val = 0;
        leading.val = true;
      } else {
        if (c === 13) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(lines, line.val);
          line.val = new _M0TPB5ArrayGcE([], 0);
          col.val = 0;
          leading.val = true;
          if ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 10) {
            i.val = i.val + 1 | 0;
          }
        } else {
          if (c === 9 && leading.val) {
            if (4 === 0) {
              $panic();
            }
            const spaces = 4 - (col.val % 4 | 0) | 0;
            const k = new _M0TPB8MutLocalGiE(0);
            while (true) {
              if (k.val < spaces) {
                _M0MPC15array5Array4pushGcE(line.val, 32);
                k.val = k.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            col.val = col.val + spaces | 0;
          } else {
            if (c === 0) {
              _M0MPC15array5Array4pushGcE(line.val, 65533);
              col.val = col.val + 1 | 0;
              leading.val = false;
            } else {
              if (c !== 32) {
                leading.val = false;
              }
              _M0MPC15array5Array4pushGcE(line.val, c);
              col.val = col.val + 1 | 0;
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(lines, line.val);
  if (_M0MPC15array5Array6lengthGUiiEE(lines) > 1 && _M0MPC15array5Array6lengthGcE(_M0MPC15array5Array2atGUiiEE(lines, _M0MPC15array5Array6lengthGUiiEE(lines) - 1 | 0)) === 0) {
    _M0MPC15array5Array3popGRPC14json10WriteFrameE(lines);
  }
  return lines;
}
function _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(input, opts) {
  const _bind = [];
  const refs = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark7LinkRefE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark7LinkRefEE(_bind, 0, 0), undefined);
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(input);
  let blocks;
  _L: {
    const _bind$2 = _M0FP212yuxuan_2dfan8moonmark28parse__blocks__with__options(lines, 0, _M0MPC15array5Array6lengthGUiiEE(lines), refs, undefined, opts);
    const _blocks = _bind$2._0;
    blocks = _blocks;
    break _L;
  }
  return { _0: blocks, _1: refs };
}
function _M0FP212yuxuan_2dfan8moonmark15parse__document(input) {
  return _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(input, _M0FP212yuxuan_2dfan8moonmark19commonmark__options());
}
function _M0FP212yuxuan_2dfan8moonmark15footnote__known(labels, label) {
  const _bind = labels.len;
  const _bind$2 = labels.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      if (l === label) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark16is__domain__char(c) {
  return _M0FP212yuxuan_2dfan8moonmark9is__alnum(c) || (c === 45 || (c === 95 || c >= 128 && (!_M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(c) && !_M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(c))));
}
function _M0FP212yuxuan_2dfan8moonmark16gfm__domain__end(chars, start, need_dot) {
  const i = new _M0TPB8MutLocalGiE(start);
  const dots = new _M0TPB8MutLocalGiE(0);
  const uscore_prev = new _M0TPB8MutLocalGiE(0);
  const uscore_cur = new _M0TPB8MutLocalGiE(0);
  const n = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (_M0FP212yuxuan_2dfan8moonmark16is__domain__char(c)) {
        if (c === 95) {
          uscore_cur.val = uscore_cur.val + 1 | 0;
        }
        i.val = i.val + 1 | 0;
        n.val = n.val + 1 | 0;
      } else {
        if (c === 46) {
          dots.val = dots.val + 1 | 0;
          uscore_prev.val = uscore_cur.val;
          uscore_cur.val = 0;
          i.val = i.val + 1 | 0;
          n.val = n.val + 1 | 0;
        } else {
          break;
        }
      }
      continue;
    } else {
      break;
    }
  }
  if (n.val === 0) {
    return undefined;
  }
  if (need_dot && dots.val === 0) {
    return undefined;
  }
  if (uscore_prev.val > 0 || uscore_cur.val > 0) {
    return undefined;
  }
  return i.val;
}
function _M0FP212yuxuan_2dfan8moonmark20gfm__trim__link__end(chars, start, end) {
  const end_pos = new _M0TPB8MutLocalGiE(end);
  while (true) {
    if (end_pos.val > start) {
      const c = _M0MPC15array5Array2atGcE(chars, end_pos.val - 1 | 0);
      if (c === 63 || (c === 33 || (c === 46 || (c === 44 || (c === 58 || (c === 42 || (c === 95 || (c === 126 || (c === 39 || c === 34))))))))) {
        end_pos.val = end_pos.val - 1 | 0;
      } else {
        if (c === 41) {
          const open = new _M0TPB8MutLocalGiE(0);
          const close = new _M0TPB8MutLocalGiE(0);
          const k = new _M0TPB8MutLocalGiE(start);
          while (true) {
            if (k.val < end_pos.val) {
              if (_M0MPC15array5Array2atGcE(chars, k.val) === 40) {
                open.val = open.val + 1 | 0;
              } else {
                if (_M0MPC15array5Array2atGcE(chars, k.val) === 41) {
                  close.val = close.val + 1 | 0;
                }
              }
              k.val = k.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (close.val > open.val) {
            end_pos.val = end_pos.val - 1 | 0;
          } else {
            break;
          }
        } else {
          if (c === 59) {
            const p = new _M0TPB8MutLocalGiE(end_pos.val - 2 | 0);
            while (true) {
              if (p.val > start && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, p.val))) {
                p.val = p.val - 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (p.val < (end_pos.val - 2 | 0) && (p.val >= start && _M0MPC15array5Array2atGcE(chars, p.val) === 38)) {
              end_pos.val = p.val;
            } else {
              end_pos.val = end_pos.val - 1 | 0;
            }
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return end_pos.val;
}
function _M0FP212yuxuan_2dfan8moonmark17try__autolink__at(chars, i) {
  const rest = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, i, _M0MPC15array5Array6lengthGcE(chars)));
  let prefix;
  if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView("https://", 0, 8))) {
    prefix = "https://";
  } else {
    if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView("http://", 0, 7))) {
      prefix = "http://";
    } else {
      if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView("ftp://", 0, 6))) {
        prefix = "ftp://";
      } else {
        if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView("www.", 0, 4))) {
          prefix = "www.";
        } else {
          return undefined;
        }
      }
    }
  }
  const is_www = prefix === "www.";
  if (is_www) {
    if (i > 0) {
      const prev = _M0MPC15array5Array2atGcE(chars, i - 1 | 0);
      if (prev !== 32 && (prev !== 9 && (prev !== 10 && (prev !== 42 && (prev !== 95 && (prev !== 126 && prev !== 40)))))) {
        return undefined;
      }
    }
  } else {
    if (i > 0 && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, i - 1 | 0))) {
      return undefined;
    }
  }
  const dom_start = i + prefix.length | 0;
  let dom_end;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark16gfm__domain__end(chars, dom_start, is_www);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _dom_end = _Some;
      dom_end = _dom_end;
      break _L;
    }
  }
  const j = new _M0TPB8MutLocalGiE(dom_end);
  while (true) {
    if (j.val < _M0MPC15array5Array6lengthGcE(chars)) {
      const c = _M0MPC15array5Array2atGcE(chars, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(c) || c === 60) {
        break;
      }
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const end_pos = _M0FP212yuxuan_2dfan8moonmark20gfm__trim__link__end(chars, i, j.val);
  if (end_pos <= dom_start) {
    return undefined;
  }
  const text = _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, i, end_pos);
  const href = is_www ? `http://${_M0FP212yuxuan_2dfan8moonmark17chars__to__string(text)}` : _M0FP212yuxuan_2dfan8moonmark17chars__to__string(text);
  return { _0: href, _1: text, _2: end_pos };
}
function _M0FP212yuxuan_2dfan8moonmark21has__protocol__before(buf, pos, protocol) {
  const p = _M0MPC16string6String9to__array(protocol);
  if (pos < _M0MPC15array5Array6lengthGcE(p)) {
    return false;
  }
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(p)) {
      if (_M0MPC15array5Array2atGcE(buf, (pos - _M0MPC15array5Array6lengthGcE(p) | 0) + k.val | 0) !== _M0MPC15array5Array2atGcE(p, k.val)) {
        return false;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (pos === _M0MPC15array5Array6lengthGcE(p)) {
    return true;
  }
  return !_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(buf, (pos - _M0MPC15array5Array6lengthGcE(p) | 0) - 1 | 0));
}
function _M0FP212yuxuan_2dfan8moonmark14try__email__at(chars, i, buf) {
  if (_M0MPC15array5Array2atGcE(chars, i) !== 64) {
    return undefined;
  }
  const start = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(buf));
  const is_xmpp = new _M0TPB8MutLocalGbE(false);
  const has_scheme = new _M0TPB8MutLocalGbE(false);
  const stop = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (start.val > 0 && !stop.val) {
      const c = _M0MPC15array5Array2atGcE(buf, start.val - 1 | 0);
      if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c) || (c === 46 || (c === 43 || (c === 45 || c === 95)))) {
        start.val = start.val - 1 | 0;
      } else {
        if (c === 58) {
          if (_M0FP212yuxuan_2dfan8moonmark21has__protocol__before(buf, start.val, "mailto:")) {
            has_scheme.val = true;
            start.val = start.val - 1 | 0;
          } else {
            if (_M0FP212yuxuan_2dfan8moonmark21has__protocol__before(buf, start.val, "xmpp:")) {
              has_scheme.val = true;
              is_xmpp.val = true;
              start.val = start.val - 1 | 0;
            } else {
              stop.val = true;
            }
          }
        } else {
          stop.val = true;
        }
      }
      continue;
    } else {
      break;
    }
  }
  const local_len = _M0MPC15array5Array6lengthGcE(buf) - start.val | 0;
  if (local_len === 0) {
    return undefined;
  }
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  const dots = new _M0TPB8MutLocalGiE(0);
  const second_at = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (j.val < _M0MPC15array5Array6lengthGcE(chars)) {
      const c = _M0MPC15array5Array2atGcE(chars, j.val);
      if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c)) {
        j.val = j.val + 1 | 0;
      } else {
        if (c === 64) {
          second_at.val = true;
          break;
        } else {
          if (c === 46 && ((j.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(chars) && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, j.val + 1 | 0)))) {
            dots.val = dots.val + 1 | 0;
            j.val = j.val + 1 | 0;
          } else {
            if (c === 47 && is_xmpp.val) {
              j.val = j.val + 1 | 0;
            } else {
              if (c === 45 || c === 95) {
                j.val = j.val + 1 | 0;
              } else {
                break;
              }
            }
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  if (second_at.val) {
    return undefined;
  }
  const dom_len = j.val - (i + 1 | 0) | 0;
  if (dom_len < 2 || dots.val === 0) {
    return undefined;
  }
  const last = _M0MPC15array5Array2atGcE(chars, j.val - 1 | 0);
  if (!_M0FP212yuxuan_2dfan8moonmark9is__alpha(last) && last !== 46) {
    return undefined;
  }
  const match_start = i - (_M0MPC15array5Array6lengthGcE(buf) - start.val | 0) | 0;
  const end_pos = _M0FP212yuxuan_2dfan8moonmark20gfm__trim__link__end(chars, match_start, j.val);
  if (end_pos <= (i + 1 | 0)) {
    return undefined;
  }
  const text = `${_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(buf, start.val, _M0MPC15array5Array6lengthGcE(buf)))}${_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, i, end_pos))}`;
  const href = has_scheme.val ? text : `mailto:${text}`;
  return { _0: start.val, _1: href, _2: text, _3: end_pos };
}
function _M0FP212yuxuan_2dfan8moonmark16gfm__split__text(chars, opts, known_footnotes, in_link) {
  const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0);
  const buf = new _M0TPB8MutLocalGRPB5ArrayGcEE(new _M0TPB5ArrayGcE([], 0));
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (opts.footnotes && ((i.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, i.val) === 91 && _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 94))) {
        const q = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
        while (true) {
          if (q.val < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, q.val) !== 93) {
            q.val = q.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (q.val < _M0MPC15array5Array6lengthGcE(chars) && q.val > (i.val + 2 | 0)) {
          const label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, i.val + 2 | 0, q.val));
          if (_M0FP212yuxuan_2dfan8moonmark15footnote__known(known_footnotes, label)) {
            if (_M0MPC15array5Array6lengthGcE(buf.val) > 0) {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(buf.val));
              buf.val = new _M0TPB5ArrayGcE([], 0);
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline11FootnoteRef(label));
            i.val = q.val + 1 | 0;
            continue;
          }
        }
        _M0MPC15array5Array4pushGcE(buf.val, 91);
        i.val = i.val + 1 | 0;
        continue;
      }
      if (opts.autolinks && !in_link) {
        let text;
        let href;
        let end_pos;
        _L: {
          _L$2: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark17try__autolink__at(chars, i.val);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _href = _x._0;
              const _text = _x._1;
              const _end_pos = _x._2;
              text = _text;
              href = _href;
              end_pos = _end_pos;
              break _L$2;
            }
            break _L;
          }
          if (_M0MPC15array5Array6lengthGcE(buf.val) > 0) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(buf.val));
            buf.val = new _M0TPB5ArrayGcE([], 0);
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(text)], 1), href, ""));
          i.val = end_pos;
          continue;
        }
        let text$2;
        let link_start;
        let href$2;
        let end_pos$2;
        _L$2: {
          _L$3: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark14try__email__at(chars, i.val, buf.val);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _link_start = _x._0;
              const _href = _x._1;
              const _text = _x._2;
              const _end_pos = _x._3;
              text$2 = _text;
              link_start = _link_start;
              href$2 = _href;
              end_pos$2 = _end_pos;
              break _L$3;
            }
            break _L$2;
          }
          if (link_start > 0) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10sub__chars(buf.val, 0, link_start)));
          }
          buf.val = new _M0TPB5ArrayGcE([], 0);
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0MPC16string6String9to__array(text$2))], 1), href$2, ""));
          i.val = end_pos$2;
          continue;
        }
      }
      _M0MPC15array5Array4pushGcE(buf.val, _M0MPC15array5Array2atGcE(chars, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGcE(buf.val) > 0) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(buf.val));
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark21merge__adjacent__text(nodes) {
  const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0);
  const buf = new _M0TPB8MutLocalGRPB5ArrayGcEE(new _M0TPB5ArrayGcE([], 0));
  const have_buf = new _M0TPB8MutLocalGbE(false);
  const _bind = nodes.len;
  const _bind$2 = nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const node = _bind$2[_];
      let chars;
      _L: {
        _L$2: {
          if (node.$tag === 0) {
            const _Text = node;
            const _chars = _Text._0;
            chars = _chars;
            break _L$2;
          } else {
            if (have_buf.val) {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(buf.val));
              buf.val = new _M0TPB5ArrayGcE([], 0);
              have_buf.val = false;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, node);
          }
          break _L;
        }
        _M0FP212yuxuan_2dfan8moonmark11push__chars(buf.val, chars);
        have_buf.val = true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (have_buf.val) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(buf.val));
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(nodes, opts, known_footnotes, in_link) {
  if (!opts.strikethrough && (!opts.autolinks && !opts.footnotes)) {
    return nodes;
  }
  const nodes$2 = _M0FP212yuxuan_2dfan8moonmark21merge__adjacent__text(nodes);
  const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0);
  const _bind = nodes$2.len;
  const _bind$2 = nodes$2.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const node = _bind$2[_];
      let children;
      _L: {
        _L$2: {
          let children$2;
          _L$3: {
            _L$4: {
              let children$3;
              _L$5: {
                _L$6: {
                  let dest;
                  let children$4;
                  let title;
                  _L$7: {
                    _L$8: {
                      let dest$2;
                      let children$5;
                      let title$2;
                      _L$9: {
                        _L$10: {
                          let children$6;
                          _L$11: {
                            _L$12: {
                              let children$7;
                              _L$13: {
                                _L$14: {
                                  let chars;
                                  _L$15: {
                                    _L$16: {
                                      switch (node.$tag) {
                                        case 0: {
                                          const _Text = node;
                                          const _chars = _Text._0;
                                          chars = _chars;
                                          break _L$16;
                                        }
                                        case 2: {
                                          const _Emph = node;
                                          const _children = _Emph._0;
                                          children$7 = _children;
                                          break _L$14;
                                        }
                                        case 3: {
                                          const _Strong = node;
                                          const _children$2 = _Strong._0;
                                          children$6 = _children$2;
                                          break _L$12;
                                        }
                                        case 4: {
                                          const _Link = node;
                                          const _children$3 = _Link._0;
                                          const _dest = _Link._1;
                                          const _title = _Link._2;
                                          dest$2 = _dest;
                                          children$5 = _children$3;
                                          title$2 = _title;
                                          break _L$10;
                                        }
                                        case 5: {
                                          const _Image = node;
                                          const _children$4 = _Image._0;
                                          const _dest$2 = _Image._1;
                                          const _title$2 = _Image._2;
                                          dest = _dest$2;
                                          children$4 = _children$4;
                                          title = _title$2;
                                          break _L$8;
                                        }
                                        case 10: {
                                          const _Strikethrough = node;
                                          const _children$5 = _Strikethrough._0;
                                          children$3 = _children$5;
                                          break _L$6;
                                        }
                                        case 12: {
                                          const _Subscript = node;
                                          const _children$6 = _Subscript._0;
                                          children$2 = _children$6;
                                          break _L$4;
                                        }
                                        case 13: {
                                          const _Superscript = node;
                                          const _children$7 = _Superscript._0;
                                          children = _children$7;
                                          break _L$2;
                                        }
                                        default: {
                                          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, node);
                                        }
                                      }
                                      break _L$15;
                                    }
                                    const parts = _M0FP212yuxuan_2dfan8moonmark16gfm__split__text(chars, opts, known_footnotes, in_link);
                                    const _bind$3 = parts.len;
                                    const _bind$4 = parts.buf;
                                    let _tmp$2 = 0;
                                    while (true) {
                                      const _$2 = _tmp$2;
                                      if (_$2 < _bind$3) {
                                        const part = _bind$4[_$2];
                                        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, part);
                                        _tmp$2 = _$2 + 1 | 0;
                                        continue;
                                      } else {
                                        break;
                                      }
                                    }
                                  }
                                  break _L$13;
                                }
                                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Emph(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$7, opts, known_footnotes, in_link)));
                              }
                              break _L$11;
                            }
                            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline6Strong(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$6, opts, known_footnotes, in_link)));
                          }
                          break _L$9;
                        }
                        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$5, opts, known_footnotes, true), dest$2, title$2));
                      }
                      break _L$7;
                    }
                    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline5Image(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$4, opts, known_footnotes, true), dest, title));
                  }
                  break _L$5;
                }
                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline13Strikethrough(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$3, opts, known_footnotes, in_link)));
              }
              break _L$3;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline9Subscript(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children$2, opts, known_footnotes, in_link)));
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, new _M0DTP212yuxuan_2dfan8moonmark6Inline11Superscript(_M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(children, opts, known_footnotes, in_link)));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark18apply__gfm__inline(nodes, opts, known_footnotes) {
  return _M0FP212yuxuan_2dfan8moonmark28apply__gfm__inline__in__link(nodes, opts, known_footnotes, false);
}
function _M0FP212yuxuan_2dfan8moonmark22is__email__local__char(c) {
  if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c)) {
    return true;
  } else {
    const _bind = c;
    let _tmp;
    switch (_bind) {
      case 46: {
        _tmp = true;
        break;
      }
      case 33: {
        _tmp = true;
        break;
      }
      case 35: {
        _tmp = true;
        break;
      }
      case 36: {
        _tmp = true;
        break;
      }
      case 37: {
        _tmp = true;
        break;
      }
      case 38: {
        _tmp = true;
        break;
      }
      case 39: {
        _tmp = true;
        break;
      }
      case 42: {
        _tmp = true;
        break;
      }
      case 43: {
        _tmp = true;
        break;
      }
      case 47: {
        _tmp = true;
        break;
      }
      case 61: {
        _tmp = true;
        break;
      }
      case 63: {
        _tmp = true;
        break;
      }
      case 94: {
        _tmp = true;
        break;
      }
      case 95: {
        _tmp = true;
        break;
      }
      case 96: {
        _tmp = true;
        break;
      }
      case 123: {
        _tmp = true;
        break;
      }
      case 124: {
        _tmp = true;
        break;
      }
      case 125: {
        _tmp = true;
        break;
      }
      case 126: {
        _tmp = true;
        break;
      }
      case 45: {
        _tmp = true;
        break;
      }
      default: {
        _tmp = false;
      }
    }
    return _tmp;
  }
}
function _M0FP212yuxuan_2dfan8moonmark19is__email__autolink(inner) {
  const len = _M0MPC15array5Array6lengthGcE(inner);
  const i = new _M0TPB8MutLocalGiE(0);
  const local_len = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len && _M0FP212yuxuan_2dfan8moonmark22is__email__local__char(_M0MPC15array5Array2atGcE(inner, i.val))) {
      local_len.val = local_len.val + 1 | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (local_len.val === 0 || (i.val >= len || _M0MPC15array5Array2atGcE(inner, i.val) !== 64)) {
    return false;
  }
  i.val = i.val + 1 | 0;
  if (i.val >= len) {
    return false;
  }
  const valid = new _M0TPB8MutLocalGbE(false);
  const done = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (!done.val) {
      if (!_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(inner, i.val))) {
        done.val = true;
        continue;
      }
      const label_start = i.val;
      i.val = i.val + 1 | 0;
      while (true) {
        if (i.val < len && (_M0FP212yuxuan_2dfan8moonmark9is__alnum(_M0MPC15array5Array2atGcE(inner, i.val)) || _M0MPC15array5Array2atGcE(inner, i.val) === 45)) {
          i.val = i.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const label_len = i.val - label_start | 0;
      if (label_len > 63 || _M0MPC15array5Array2atGcE(inner, i.val - 1 | 0) === 45) {
        done.val = true;
        continue;
      }
      if (i.val >= len) {
        valid.val = true;
        done.val = true;
        continue;
      }
      if (_M0MPC15array5Array2atGcE(inner, i.val) !== 46) {
        done.val = true;
        continue;
      }
      i.val = i.val + 1 | 0;
      if (i.val >= len) {
        done.val = true;
      }
      continue;
    } else {
      break;
    }
  }
  return valid.val;
}
function _M0FP212yuxuan_2dfan8moonmark13parse__scheme(inner) {
  if (_M0MPC15array5Array6lengthGcE(inner) < 3) {
    return undefined;
  }
  if (!_M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(inner, 0))) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(inner) && i.val < 32) {
      const c = _M0MPC15array5Array2atGcE(inner, i.val);
      if (c === 58) {
        if (i.val >= 2 && (i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(inner)) {
          return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(inner);
        }
        return undefined;
      }
      if (!(_M0FP212yuxuan_2dfan8moonmark9is__alnum(c) || (c === 43 || (c === 46 || c === 45)))) {
        return undefined;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark15parse__autolink(text, i) {
  const len = _M0MPC15array5Array6lengthGcE(text);
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  while (true) {
    if (j.val < len) {
      const c = _M0MPC15array5Array2atGcE(text, j.val);
      if (c === 62) {
        break;
      }
      if (c === 32 || (c === 10 || (c === 60 || (c < 32 || c === 127)))) {
        return undefined;
      }
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (j.val >= len || _M0MPC15array5Array2atGcE(text, j.val) !== 62) {
    return undefined;
  }
  const inner = _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i + 1 | 0, j.val);
  if (_M0MPC15array5Array6lengthGcE(inner) === 0) {
    return undefined;
  }
  let dest;
  _L: {
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark13parse__scheme(inner);
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _dest = _Some;
        dest = _dest;
        break _L$2;
      }
      break _L;
    }
    return { _0: new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(inner)], 1), dest, ""), _1: j.val + 1 | 0 };
  }
  if (_M0FP212yuxuan_2dfan8moonmark19is__email__autolink(inner)) {
    const addr = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(inner);
    return { _0: new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(inner)], 1), `mailto:${addr}`, ""), _1: j.val + 1 | 0 };
  }
  return undefined;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self) {
  if (_M0MPC15array5Array6lengthGcE(self.buf) > 0) {
    const b = self.buf;
    self.buf = new _M0TPB5ArrayGcE([], 0);
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(b));
    return;
  } else {
    return;
  }
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(self, node) {
  _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, node);
}
function _M0FP212yuxuan_2dfan8moonmark19find__backtick__run(chars, start, n) {
  const len = _M0MPC15array5Array6lengthGcE(chars);
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if (i.val < len) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 96) {
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < len && _M0MPC15array5Array2atGcE(chars, j.val) === 96) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if ((j.val - i.val | 0) === n) {
          return i.val;
        }
        i.val = j.val;
      } else {
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser17handle__backticks(self, i) {
  const text = self.text;
  const len = _M0MPC15array5Array6lengthGcE(text);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < len && _M0MPC15array5Array2atGcE(text, j.val) === 96) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const n = j.val - i | 0;
  let end;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19find__backtick__run(text, j.val, n);
    if (_bind === undefined) {
      const k = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (k.val < n) {
          _M0MPC15array5Array4pushGcE(self.buf, 96);
          k.val = k.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return j.val;
    } else {
      const _Some = _bind;
      const _end = _Some;
      end = _end;
      break _L;
    }
  }
  const content = new _M0TPB8MutLocalGRPB5ArrayGcEE(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, j.val, end));
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(content.val)) {
      if (_M0MPC15array5Array2atGcE(content.val, k.val) === 10) {
        _M0MPC15array5Array3setGcE(content.val, k.val, 32);
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGcE(content.val) >= 2 && (_M0MPC15array5Array2atGcE(content.val, 0) === 32 && _M0MPC15array5Array2atGcE(content.val, _M0MPC15array5Array6lengthGcE(content.val) - 1 | 0) === 32)) {
    const all_spaces = new _M0TPB8MutLocalGbE(true);
    const _bind = content.val;
    const _bind$2 = _bind.len;
    const _bind$3 = _bind.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const ch = _bind$3[_];
        if (ch !== 32) {
          all_spaces.val = false;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (!all_spaces.val) {
      content.val = _M0FP212yuxuan_2dfan8moonmark10sub__chars(content.val, 1, _M0MPC15array5Array6lengthGcE(content.val) - 1 | 0);
    }
  }
  _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(self, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Code(content.val));
  return end + n | 0;
}
function _M0FP212yuxuan_2dfan8moonmark9is__punct(c) {
  if (_M0MPC14char4Char22is__ascii__punctuation(c)) {
    return true;
  }
  const cp = c;
  const lo = new _M0TPB8MutLocalGiE(0);
  const hi = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGUiiEE(_M0FP212yuxuan_2dfan8moonmark13punct__ranges));
  while (true) {
    if (lo.val < hi.val) {
      if (2 === 0) {
        $panic();
      }
      const mid = (lo.val + hi.val | 0) / 2 | 0;
      let s;
      let e;
      _L: {
        const _bind = _M0MPC15array5Array2atGUiiEE(_M0FP212yuxuan_2dfan8moonmark13punct__ranges, mid);
        const _s = _bind._0;
        const _e = _bind._1;
        s = _s;
        e = _e;
        break _L;
      }
      if (cp < s) {
        hi.val = mid;
      } else {
        if (cp > e) {
          lo.val = mid + 1 | 0;
        } else {
          return true;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark15delim__flanking(text, start, end, kind) {
  const before_ws = start > 0 ? _M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(_M0MPC15array5Array2atGcE(text, start - 1 | 0)) : true;
  const before_punct = start > 0 ? _M0FP212yuxuan_2dfan8moonmark9is__punct(_M0MPC15array5Array2atGcE(text, start - 1 | 0)) : false;
  const after_ws = end < _M0MPC15array5Array6lengthGcE(text) ? _M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(_M0MPC15array5Array2atGcE(text, end)) : true;
  const after_punct = end < _M0MPC15array5Array6lengthGcE(text) ? _M0FP212yuxuan_2dfan8moonmark9is__punct(_M0MPC15array5Array2atGcE(text, end)) : false;
  const left_flanking = !after_ws && (!after_punct || (before_ws || before_punct));
  const right_flanking = !before_ws && (!before_punct || (after_ws || after_punct));
  return kind === 42 ? { _0: left_flanking, _1: right_flanking } : { _0: left_flanking && (!right_flanking || before_punct), _1: right_flanking && (!left_flanking || after_punct) };
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__caret__run(self, i) {
  const text = self.text;
  const len = _M0MPC15array5Array6lengthGcE(text);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < len && _M0MPC15array5Array2atGcE(text, j.val) === 94) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const n = j.val - i | 0;
  let can_open;
  let can_close;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark15delim__flanking(text, i, j.val, 42);
    const _can_open = _bind._0;
    const _can_close = _bind._1;
    can_open = _can_open;
    can_close = _can_close;
    break _L;
  }
  _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
  const idx = _M0MPC15array5Array6lengthGUiiEE(self.nodes);
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i, j.val)));
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.delims, new _M0TP212yuxuan_2dfan8moonmark5Delim(94, idx, i, n, n, can_open, can_close, true, false, -1, false));
  return j.val;
}
function _M0FP212yuxuan_2dfan8moonmark10run__chars(c, n) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      _M0MPC15array5Array4pushGcE(out, c);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser12insert__node(self, pos, node) {
  _M0MPC15array5Array6insertGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, pos, node);
  const d = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (d.val < _M0MPC15array5Array6lengthGUiiEE(self.delims)) {
      if (_M0MPC15array5Array2atGUiiEE(self.delims, d.val).node_idx >= pos) {
        const _bind = _M0MPC15array5Array2atGUiiEE(self.delims, d.val);
        _bind.node_idx = _bind.node_idx + 1 | 0;
      }
      if (_M0MPC15array5Array2atGUiiEE(self.delims, d.val).bang_idx >= pos) {
        const _bind = _M0MPC15array5Array2atGUiiEE(self.delims, d.val);
        _bind.bang_idx = _bind.bang_idx + 1 | 0;
      }
      d.val = d.val + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser14form__emphasis(self, found, current) {
  const opener = _M0MPC15array5Array2atGUiiEE(self.delims, found);
  const closer = _M0MPC15array5Array2atGUiiEE(self.delims, current);
  const used = opener.kind === 126 ? opener.length : opener.kind === 94 ? 1 : opener.length >= 2 && closer.length >= 2 ? 2 : 1;
  const k = new _M0TPB8MutLocalGiE(found + 1 | 0);
  while (true) {
    if (k.val < current) {
      _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, found + 1 | 0);
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const o_idx = opener.node_idx;
  const c_idx = closer.node_idx;
  const children = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0);
  const n = new _M0TPB8MutLocalGiE(o_idx + 1 | 0);
  while (true) {
    if (n.val < c_idx) {
      let x;
      _L: {
        _L$2: {
          const _bind = _M0MPC15array5Array2atGUiiEE(self.nodes, n.val);
          if (_bind.$tag === 9) {
          } else {
            x = _bind;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(children, x);
      }
      n.val = n.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const node = opener.kind === 126 ? (opener.length === 1 && (self.opts.subscript && !self.opts.strikethrough) ? new _M0DTP212yuxuan_2dfan8moonmark6Inline9Subscript(children) : new _M0DTP212yuxuan_2dfan8moonmark6Inline13Strikethrough(children)) : opener.kind === 94 ? new _M0DTP212yuxuan_2dfan8moonmark6Inline11Superscript(children) : used === 2 ? new _M0DTP212yuxuan_2dfan8moonmark6Inline6Strong(children) : new _M0DTP212yuxuan_2dfan8moonmark6Inline4Emph(children);
  const m = new _M0TPB8MutLocalGiE(o_idx + 1 | 0);
  while (true) {
    if (m.val < c_idx) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, m.val, _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__);
      m.val = m.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const open_rem = opener.length - used | 0;
  const close_rem = closer.length - used | 0;
  if (open_rem > 0) {
    _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, o_idx, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10run__chars(opener.kind, open_rem)));
    _M0MP212yuxuan_2dfan8moonmark12InlineParser12insert__node(self, o_idx + 1 | 0, node);
    if (close_rem > 0) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, c_idx + 1 | 0, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10run__chars(closer.kind, close_rem)));
    } else {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, c_idx + 1 | 0, _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__);
    }
  } else {
    _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, o_idx, node);
    if (close_rem > 0) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, c_idx, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10run__chars(closer.kind, close_rem)));
    } else {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, c_idx, _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__);
    }
  }
  _M0MPC15array5Array2atGUiiEE(self.delims, found).length = open_rem;
  _M0MPC15array5Array2atGUiiEE(self.delims, found + 1 | 0).length = close_rem;
  const closer_idx = new _M0TPB8MutLocalGiE(found + 1 | 0);
  if (open_rem === 0) {
    _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, found);
    closer_idx.val = found;
  }
  if (close_rem === 0) {
    _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, closer_idx.val);
  }
  return closer_idx.val;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser17process__emphasis(self, stack_bottom) {
  const _bind = [];
  const openers_bottom = new _M0TPB8MutLocalGRPB3MapGUcibEiEE(_M0MPB3Map3MapGUcibEiE(new _M0TPB9ArrayViewGUUcibEiEE(_bind, 0, 0), undefined));
  const current = new _M0TPB8MutLocalGiE(stack_bottom + 1 | 0);
  while (true) {
    if (current.val < _M0MPC15array5Array6lengthGUiiEE(self.delims)) {
      const closer = _M0MPC15array5Array2atGUiiEE(self.delims, current.val);
      if (closer.kind === 91 || !closer.can_close) {
        current.val = current.val + 1 | 0;
        continue;
      }
      const _tmp = closer.kind;
      if (3 === 0) {
        $panic();
      }
      const key = { _0: _tmp, _1: closer.orig_length % 3 | 0, _2: closer.can_open };
      const bound = new _M0TPB8MutLocalGiE(stack_bottom);
      let b;
      _L: {
        _L$2: {
          const _bind$2 = _M0MPB3Map3getGUcibEiE(openers_bottom.val, key);
          if (_bind$2 === undefined) {
          } else {
            const _Some = _bind$2;
            const _b = _Some;
            b = _b;
            break _L$2;
          }
          break _L;
        }
        if (b > bound.val) {
          bound.val = b;
        }
      }
      const j = new _M0TPB8MutLocalGiE(current.val - 1 | 0);
      const found = new _M0TPB8MutLocalGiE(-1);
      while (true) {
        if (j.val > bound.val) {
          const opener = _M0MPC15array5Array2atGUiiEE(self.delims, j.val);
          if (opener.kind === closer.kind && (opener.can_open && (opener.kind !== 126 || opener.length === closer.length))) {
            let valid;
            if (!closer.can_open && !opener.can_close) {
              valid = true;
            } else {
              let _tmp$2;
              if (3 === 0) {
                $panic();
              }
              if ((closer.orig_length % 3 | 0) === 0) {
                _tmp$2 = true;
              } else {
                if (3 === 0) {
                  $panic();
                }
                _tmp$2 = ((opener.orig_length + closer.orig_length | 0) % 3 | 0) !== 0;
              }
              valid = _tmp$2;
            }
            if (valid) {
              found.val = j.val;
              break;
            }
          }
          j.val = j.val - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (found.val < 0) {
        _M0MPB3Map3setGUcibEiE(openers_bottom.val, key, current.val - 1 | 0);
        if (!closer.can_open) {
          _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, current.val);
        } else {
          current.val = current.val + 1 | 0;
        }
        continue;
      }
      current.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser14form__emphasis(self, found.val, current.val);
      const _bind$2 = [];
      openers_bottom.val = _M0MPB3Map3MapGUcibEiE(new _M0TPB9ArrayViewGUUcibEiEE(_bind$2, 0, 0), undefined);
      continue;
    } else {
      break;
    }
  }
  if (stack_bottom >= 0) {
    while (true) {
      if (_M0MPC15array5Array6lengthGUiiEE(self.delims) > (stack_bottom + 1 | 0)) {
        _M0MPC15array5Array3popGRPC14json10WriteFrameE(self.delims);
        continue;
      } else {
        return;
      }
    }
  } else {
    return;
  }
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser12finish__link(self, opener_idx, dest, title, end_pos, is_image) {
  _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
  _M0MP212yuxuan_2dfan8moonmark12InlineParser17process__emphasis(self, opener_idx);
  const opener = _M0MPC15array5Array2atGUiiEE(self.delims, opener_idx);
  const children = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0);
  const k = new _M0TPB8MutLocalGiE(opener.node_idx + 1 | 0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(self.nodes)) {
      let n;
      _L: {
        _L$2: {
          const _bind = _M0MPC15array5Array2atGUiiEE(self.nodes, k.val);
          if (_bind.$tag === 9) {
          } else {
            n = _bind;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(children, n);
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const node = is_image ? new _M0DTP212yuxuan_2dfan8moonmark6Inline5Image(children, dest, title) : new _M0DTP212yuxuan_2dfan8moonmark6Inline4Link(children, dest, title);
  const m = new _M0TPB8MutLocalGiE(opener.node_idx + 1 | 0);
  while (true) {
    if (m.val < _M0MPC15array5Array6lengthGUiiEE(self.nodes)) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, m.val, _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__);
      m.val = m.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, opener.node_idx, node);
  if (is_image) {
    if (opener.bang_idx >= 0) {
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(self.nodes, opener.bang_idx, _M0DTP212yuxuan_2dfan8moonmark6Inline7Removed__);
    }
  } else {
    const d = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (d.val < opener_idx) {
        if (_M0MPC15array5Array2atGUiiEE(self.delims, d.val).kind === 91 && !_M0MPC15array5Array2atGUiiEE(self.delims, d.val).is_image) {
          _M0MPC15array5Array2atGUiiEE(self.delims, d.val).active = false;
        }
        d.val = d.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, opener_idx);
  return end_pos;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser19parse__inline__link(self, open_paren) {
  const text = self.text;
  const p = new _M0TPB8MutLocalGiE(open_paren + 1 | 0);
  let np;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(text, p.val);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _np = _Some;
      np = _np;
      break _L;
    }
  }
  p.val = np;
  if (p.val < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, p.val) === 41) {
    return { _0: "", _1: "", _2: p.val + 1 | 0 };
  }
  const dest_res = _M0FP212yuxuan_2dfan8moonmark24parse__link__destination(text, p.val);
  let dest;
  let after_dest;
  _L$2: {
    let _bind;
    if (dest_res === undefined) {
      return undefined;
    } else {
      const _Some = dest_res;
      const _r = _Some;
      _bind = _r;
    }
    const _dest = _bind._0;
    const _after_dest = _bind._1;
    dest = _dest;
    after_dest = _after_dest;
    break _L$2;
  }
  const beforetitle = after_dest;
  const title = new _M0TPB8MutLocalGsE("");
  const after_title = new _M0TPB8MutLocalGiE(after_dest);
  let np$2;
  _L$3: {
    _L$4: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(text, after_dest);
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _np = _Some;
        if (_np > beforetitle) {
          np$2 = _np;
          break _L$4;
        }
      }
      break _L$3;
    }
    if (np$2 < _M0MPC15array5Array6lengthGcE(text) && (_M0MPC15array5Array2atGcE(text, np$2) === 34 || (_M0MPC15array5Array2atGcE(text, np$2) === 39 || _M0MPC15array5Array2atGcE(text, np$2) === 40))) {
      let t;
      let at;
      _L$5: {
        _L$6: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark18parse__link__title(text, np$2);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _t = _x._0;
            const _at = _x._1;
            t = _t;
            at = _at;
            break _L$6;
          }
          break _L$5;
        }
        title.val = t;
        after_title.val = at;
      }
    }
  }
  const start = _M0IP016_24default__implPB2Eq10not__equalGsE(title.val, "") ? after_title.val : beforetitle;
  let np$3;
  _L$4: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19skip__ws__no__blank(text, start);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _np = _Some;
      np$3 = _np;
      break _L$4;
    }
  }
  return np$3 < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, np$3) === 41 ? { _0: _M0FP212yuxuan_2dfan8moonmark16decode__entities(dest), _1: _M0FP212yuxuan_2dfan8moonmark16decode__entities(title.val), _2: np$3 + 1 | 0 } : undefined;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser9try__link(self, close_pos, opener_idx) {
  const opener = _M0MPC15array5Array2atGUiiEE(self.delims, opener_idx);
  const text = self.text;
  const after = close_pos + 1 | 0;
  if (after < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, after) === 40) {
    let title;
    let dest;
    let end_pos;
    _L: {
      _L$2: {
        const _bind = _M0MP212yuxuan_2dfan8moonmark12InlineParser19parse__inline__link(self, after);
        if (_bind === undefined) {
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _dest = _x._0;
          const _title = _x._1;
          const _end_pos = _x._2;
          title = _title;
          dest = _dest;
          end_pos = _end_pos;
          break _L$2;
        }
        break _L;
      }
      return _M0MP212yuxuan_2dfan8moonmark12InlineParser12finish__link(self, opener_idx, dest, title, end_pos, opener.is_image);
    }
  }
  if (after < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, after) === 91) {
    let label;
    let end_pos;
    _L: {
      _L$2: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark18parse__link__label(text, after);
        if (_bind === undefined) {
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _label = _x._0;
          const _end_pos = _x._1;
          label = _label;
          end_pos = _end_pos;
          break _L$2;
        }
        break _L;
      }
      if ((end_pos - after | 0) > 2) {
        const key = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(label));
        let r;
        _L$3: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark7LinkRefE(self.refs, key);
          if (_bind === undefined) {
            return undefined;
          } else {
            const _Some = _bind;
            const _r = _Some;
            r = _r;
            break _L$3;
          }
        }
        return _M0MP212yuxuan_2dfan8moonmark12InlineParser12finish__link(self, opener_idx, r.dest, r.title, end_pos, opener.is_image);
      }
    }
  }
  if ((after + 1 | 0) < _M0MPC15array5Array6lengthGcE(text) && (_M0MPC15array5Array2atGcE(text, after) === 91 && _M0MPC15array5Array2atGcE(text, after + 1 | 0) === 93)) {
    const label = _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, opener.char_pos + 1 | 0, close_pos);
    const key = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(label));
    let r;
    _L: {
      _L$2: {
        const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark7LinkRefE(self.refs, key);
        if (_bind === undefined) {
        } else {
          const _Some = _bind;
          const _r = _Some;
          r = _r;
          break _L$2;
        }
        break _L;
      }
      return _M0MP212yuxuan_2dfan8moonmark12InlineParser12finish__link(self, opener_idx, r.dest, r.title, after + 2 | 0, opener.is_image);
    }
  }
  if (opener.bracket_after) {
    return undefined;
  }
  const label = _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, opener.char_pos + 1 | 0, close_pos);
  const key = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(label));
  let r;
  _L: {
    const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark7LinkRefE(self.refs, key);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _r = _Some;
      r = _r;
      break _L;
    }
  }
  return _M0MP212yuxuan_2dfan8moonmark12InlineParser12finish__link(self, opener_idx, r.dest, r.title, after, opener.is_image);
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser22handle__close__bracket(self, i) {
  const d = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGUiiEE(self.delims) - 1 | 0);
  const opener_idx = new _M0TPB8MutLocalGiE(-1);
  while (true) {
    if (d.val >= 0) {
      if (_M0MPC15array5Array2atGUiiEE(self.delims, d.val).kind === 91) {
        opener_idx.val = d.val;
        break;
      }
      d.val = d.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (opener_idx.val < 0) {
    _M0MPC15array5Array4pushGcE(self.buf, 93);
    return i + 1 | 0;
  }
  if (!_M0MPC15array5Array2atGUiiEE(self.delims, opener_idx.val).active) {
    _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, opener_idx.val);
    _M0MPC15array5Array4pushGcE(self.buf, 93);
    return i + 1 | 0;
  }
  const _bind = _M0MP212yuxuan_2dfan8moonmark12InlineParser9try__link(self, i, opener_idx.val);
  if (_bind === undefined) {
    _M0MPC15array5Array6removeGRP212yuxuan_2dfan8moonmark5DelimE(self.delims, opener_idx.val);
    _M0MPC15array5Array4pushGcE(self.buf, 93);
    return i + 1 | 0;
  } else {
    const _Some = _bind;
    const _end_pos = _Some;
    return _end_pos;
  }
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__delim__run(self, i, kind) {
  const text = self.text;
  const len = _M0MPC15array5Array6lengthGcE(text);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < len && _M0MPC15array5Array2atGcE(text, j.val) === kind) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const n = j.val - i | 0;
  let can_open;
  let can_close;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark15delim__flanking(text, i, j.val, kind);
    const _can_open = _bind._0;
    const _can_close = _bind._1;
    can_open = _can_open;
    can_close = _can_close;
    break _L;
  }
  _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
  const idx = _M0MPC15array5Array6lengthGUiiEE(self.nodes);
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i, j.val)));
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.delims, new _M0TP212yuxuan_2dfan8moonmark5Delim(kind, idx, i, n, n, can_open, can_close, true, false, -1, false));
  return j.val;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser14handle__dollar(self, i) {
  const text = self.text;
  const len = _M0MPC15array5Array6lengthGcE(text);
  if ((i + 1 | 0) < len && _M0MPC15array5Array2atGcE(text, i + 1 | 0) === 36) {
    const j = new _M0TPB8MutLocalGiE(i + 2 | 0);
    while (true) {
      if ((j.val + 1 | 0) < len && (!(_M0MPC15array5Array2atGcE(text, j.val) === 36 && _M0MPC15array5Array2atGcE(text, j.val + 1 | 0) === 36) && _M0MPC15array5Array2atGcE(text, j.val) !== 10)) {
        j.val = j.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if ((j.val + 1 | 0) < len && (_M0MPC15array5Array2atGcE(text, j.val) === 36 && _M0MPC15array5Array2atGcE(text, j.val + 1 | 0) === 36)) {
      const content = _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i + 2 | 0, j.val);
      if (_M0MPC15array5Array6lengthGcE(content) > 0 && (_M0MPC15array5Array2atGcE(content, 0) !== 32 && _M0MPC15array5Array2atGcE(content, _M0MPC15array5Array6lengthGcE(content) - 1 | 0) !== 32)) {
        _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline11MathDisplay(content));
        return j.val + 2 | 0;
      }
    }
    _M0MPC15array5Array4pushGcE(self.buf, 36);
    _M0MPC15array5Array4pushGcE(self.buf, 36);
    return i + 2 | 0;
  }
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  while (true) {
    if (j.val < len && (_M0MPC15array5Array2atGcE(text, j.val) !== 36 && _M0MPC15array5Array2atGcE(text, j.val) !== 10)) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (j.val < len && _M0MPC15array5Array2atGcE(text, j.val) === 36) {
    const content = _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i + 1 | 0, j.val);
    if (_M0MPC15array5Array6lengthGcE(content) > 0 && (_M0MPC15array5Array2atGcE(content, 0) !== 32 && _M0MPC15array5Array2atGcE(content, _M0MPC15array5Array6lengthGcE(content) - 1 | 0) !== 32)) {
      _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline10MathInline(content));
      return j.val + 1 | 0;
    }
  }
  _M0MPC15array5Array4pushGcE(self.buf, 36);
  return i + 1 | 0;
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__tilde__run(self, i) {
  const text = self.text;
  const len = _M0MPC15array5Array6lengthGcE(text);
  const j = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (j.val < len && _M0MPC15array5Array2atGcE(text, j.val) === 126) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ((j.val - i | 0) === 1 || (j.val - i | 0) === 2 && self.opts.strikethrough) {
    const n = j.val - i | 0;
    let can_open;
    let can_close;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark15delim__flanking(text, i, j.val, 42);
      const _can_open = _bind._0;
      const _can_close = _bind._1;
      can_open = _can_open;
      can_close = _can_close;
      break _L;
    }
    _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(self);
    const idx = _M0MPC15array5Array6lengthGUiiEE(self.nodes);
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i, j.val)));
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(self.delims, new _M0TP212yuxuan_2dfan8moonmark5Delim(126, idx, i, n, n, can_open, can_close, true, false, -1, false));
    return j.val;
  } else {
    const k = new _M0TPB8MutLocalGiE(i);
    while (true) {
      if (k.val < j.val) {
        _M0MPC15array5Array4pushGcE(self.buf, 126);
        k.val = k.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return j.val;
  }
}
function _M0MP212yuxuan_2dfan8moonmark12InlineParser20mark__bracket__after(self) {
  const d = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGUiiEE(self.delims) - 1 | 0);
  while (true) {
    if (d.val >= 0) {
      if (_M0MPC15array5Array2atGUiiEE(self.delims, d.val).kind === 91) {
        _M0MPC15array5Array2atGUiiEE(self.delims, d.val).bracket_after = true;
        return undefined;
      }
      d.val = d.val - 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, refs, opts, known_footnotes) {
  const p = new _M0TP212yuxuan_2dfan8moonmark12InlineParser(text, refs, new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark6InlineE([], 0), new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5DelimE([], 0), new _M0TPB5ArrayGcE([], 0), opts);
  const len = _M0MPC15array5Array6lengthGcE(text);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len) {
      const c = _M0MPC15array5Array2atGcE(text, i.val);
      if (c === 10) {
        const trailing = new _M0TPB8MutLocalGiE(0);
        const k = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(p.buf));
        while (true) {
          if (k.val > 0 && _M0MPC15array5Array2atGcE(p.buf, k.val - 1 | 0) === 32) {
            trailing.val = trailing.val + 1 | 0;
            k.val = k.val - 1 | 0;
            continue;
          } else {
            break;
          }
        }
        while (true) {
          if (_M0MPC15array5Array6lengthGcE(p.buf) > k.val) {
            _M0MPC15array5Array3popGcE(p.buf);
            continue;
          } else {
            break;
          }
        }
        _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(p);
        if (trailing.val >= 2) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, _M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak__);
        } else {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, _M0DTP212yuxuan_2dfan8moonmark6Inline9SoftBreak__);
        }
        i.val = i.val + 1 | 0;
      } else {
        if (c === 92) {
          if ((i.val + 1 | 0) < len && _M0FP212yuxuan_2dfan8moonmark16is__ascii__punct(_M0MPC15array5Array2atGcE(text, i.val + 1 | 0))) {
            _M0MPC15array5Array4pushGcE(p.buf, _M0MPC15array5Array2atGcE(text, i.val + 1 | 0));
            i.val = i.val + 2 | 0;
          } else {
            if ((i.val + 1 | 0) < len && _M0MPC15array5Array2atGcE(text, i.val + 1 | 0) === 10) {
              _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(p);
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, _M0DTP212yuxuan_2dfan8moonmark6Inline9HardBreak__);
              i.val = i.val + 2 | 0;
            } else {
              _M0MPC15array5Array4pushGcE(p.buf, 92);
              i.val = i.val + 1 | 0;
            }
          }
        } else {
          if (c === 96) {
            i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser17handle__backticks(p, i.val);
          } else {
            if (c === 42 || c === 95) {
              i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__delim__run(p, i.val, c);
            } else {
              if (c === 94 && opts.superscript) {
                i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__caret__run(p, i.val);
              } else {
                if (c === 36 && opts.math) {
                  i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser14handle__dollar(p, i.val);
                } else {
                  if (c === 126 && (opts.strikethrough || opts.subscript)) {
                    i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser18handle__tilde__run(p, i.val);
                  } else {
                    if (c === 91) {
                      if (opts.footnotes && ((i.val + 1 | 0) < len && _M0MPC15array5Array2atGcE(text, i.val + 1 | 0) === 94)) {
                        const q = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
                        while (true) {
                          if (q.val < len && (_M0MPC15array5Array2atGcE(text, q.val) !== 93 && _M0MPC15array5Array2atGcE(text, q.val) !== 10)) {
                            q.val = q.val + 1 | 0;
                            continue;
                          } else {
                            break;
                          }
                        }
                        if (q.val < len && (_M0MPC15array5Array2atGcE(text, q.val) === 93 && q.val > (i.val + 2 | 0))) {
                          const label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i.val + 2 | 0, q.val));
                          if (_M0FP212yuxuan_2dfan8moonmark15footnote__known(known_footnotes, label)) {
                            _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(p, new _M0DTP212yuxuan_2dfan8moonmark6Inline11FootnoteRef(label));
                            i.val = q.val + 1 | 0;
                            continue;
                          }
                        }
                      }
                      _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(p);
                      const idx = _M0MPC15array5Array6lengthGUiiEE(p.nodes);
                      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(new _M0TPB5ArrayGcE([91], 1)));
                      _M0MP212yuxuan_2dfan8moonmark12InlineParser20mark__bracket__after(p);
                      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.delims, new _M0TP212yuxuan_2dfan8moonmark5Delim(91, idx, i.val, 1, 1, false, false, true, false, -1, false));
                      i.val = i.val + 1 | 0;
                    } else {
                      if (c === 33) {
                        if ((i.val + 1 | 0) < len && _M0MPC15array5Array2atGcE(text, i.val + 1 | 0) === 91) {
                          _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(p);
                          const bang_idx = _M0MPC15array5Array6lengthGUiiEE(p.nodes);
                          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(new _M0TPB5ArrayGcE([33], 1)));
                          const idx = _M0MPC15array5Array6lengthGUiiEE(p.nodes);
                          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.nodes, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(new _M0TPB5ArrayGcE([91], 1)));
                          _M0MP212yuxuan_2dfan8moonmark12InlineParser20mark__bracket__after(p);
                          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(p.delims, new _M0TP212yuxuan_2dfan8moonmark5Delim(91, idx, i.val + 1 | 0, 1, 1, false, false, true, true, bang_idx, false));
                          i.val = i.val + 2 | 0;
                        } else {
                          _M0MPC15array5Array4pushGcE(p.buf, 33);
                          i.val = i.val + 1 | 0;
                        }
                      } else {
                        if (c === 93) {
                          i.val = _M0MP212yuxuan_2dfan8moonmark12InlineParser22handle__close__bracket(p, i.val);
                        } else {
                          if (c === 60) {
                            let node;
                            let end_pos;
                            _L: {
                              _L$2: {
                                const _bind = _M0FP212yuxuan_2dfan8moonmark15parse__autolink(text, i.val);
                                if (_bind === undefined) {
                                  let end_pos$2;
                                  _L$3: {
                                    _L$4: {
                                      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark16parse__html__tag(text, i.val);
                                      if (_bind$2 === undefined) {
                                        _M0MPC15array5Array4pushGcE(p.buf, 60);
                                        i.val = i.val + 1 | 0;
                                      } else {
                                        const _Some = _bind$2;
                                        const _end_pos = _Some;
                                        end_pos$2 = _end_pos;
                                        break _L$4;
                                      }
                                      break _L$3;
                                    }
                                    _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(p, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Html(_M0FP212yuxuan_2dfan8moonmark10sub__chars(text, i.val, end_pos$2)));
                                    i.val = end_pos$2;
                                  }
                                } else {
                                  const _Some = _bind;
                                  const _x = _Some;
                                  const _node = _x._0;
                                  const _end_pos = _x._1;
                                  node = _node;
                                  end_pos = _end_pos;
                                  break _L$2;
                                }
                                break _L;
                              }
                              _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(p, node);
                              i.val = end_pos;
                            }
                          } else {
                            if (c === 38) {
                              let decoded;
                              let end_pos;
                              _L: {
                                _L$2: {
                                  const _bind = _M0FP212yuxuan_2dfan8moonmark13parse__entity(text, i.val);
                                  if (_bind === undefined) {
                                    _M0MPC15array5Array4pushGcE(p.buf, 38);
                                    i.val = i.val + 1 | 0;
                                  } else {
                                    const _Some = _bind;
                                    const _x = _Some;
                                    const _decoded = _x._0;
                                    const _end_pos = _x._1;
                                    decoded = _decoded;
                                    end_pos = _end_pos;
                                    break _L$2;
                                  }
                                  break _L;
                                }
                                _M0MP212yuxuan_2dfan8moonmark12InlineParser4emit(p, new _M0DTP212yuxuan_2dfan8moonmark6Inline4Text(decoded));
                                i.val = end_pos;
                              }
                            } else {
                              _M0MPC15array5Array4pushGcE(p.buf, c);
                              i.val = i.val + 1 | 0;
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  _M0MP212yuxuan_2dfan8moonmark12InlineParser10flush__buf(p);
  _M0MP212yuxuan_2dfan8moonmark12InlineParser17process__emphasis(p, -1);
  return _M0FP212yuxuan_2dfan8moonmark18apply__gfm__inline(p.nodes, opts, known_footnotes);
}
function _M0FP212yuxuan_2dfan8moonmark7slugify(text) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = _M0MPC16string6String9to__array(text);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c) || c >= 128) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP212yuxuan_2dfan8moonmark18unicode__lowercase(c));
      } else {
        if (c === 32 || c === 45) {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 45);
        } else {
          if (c === 95) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 95);
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark14unique__anchor(slug, used) {
  let n;
  _L: {
    const _bind = _M0MPB3Map3getGsiE(used, slug);
    if (_bind === undefined) {
      _M0MPB3Map3setGsiE(used, slug, 0);
      return slug;
    } else {
      const _Some = _bind;
      const _n = _Some;
      n = _n;
      break _L;
    }
  }
  const next = n + 1 | 0;
  _M0MPB3Map3setGsiE(used, slug, next);
  return `${slug}-${_M0MPC13int3Int18to__string_2einner(next, 10)}`;
}
function _M0FP212yuxuan_2dfan8moonmark19table__of__contents(input) {
  let blocks;
  let refs;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark15parse__document(input);
    const _blocks = _bind._0;
    const _refs = _bind._1;
    blocks = _blocks;
    refs = _refs;
    break _L;
  }
  const opts = _M0FP212yuxuan_2dfan8moonmark19commonmark__options();
  const entries = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark8TocEntryE([], 0);
  const _bind = [];
  const used = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined);
  const _bind$2 = blocks.len;
  const _bind$3 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const b = _bind$3[_];
      let level;
      let text;
      _L$2: {
        _L$3: {
          if (b.$tag === 0) {
            const _Heading = b;
            const _level = _Heading._0;
            const _text = _Heading._1;
            level = _level;
            text = _text;
            break _L$3;
          }
          break _L$2;
        }
        const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, refs, opts, new _M0TPB5ArrayGsE([], 0));
        const plain = _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes);
        const anchor = _M0FP212yuxuan_2dfan8moonmark14unique__anchor(_M0FP212yuxuan_2dfan8moonmark7slugify(plain), used);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark8TocEntry(level, plain, anchor));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return entries;
}
function _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c === 38) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "&amp;");
      } else {
        if (c === 60) {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "&lt;");
        } else {
          if (c === 62) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "&gt;");
          } else {
            if (c === 34) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, "&quot;");
            } else {
              _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark17escape__text__str(s) {
  return _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(_M0MPC16string6String9to__array(s));
}
function _M0FP212yuxuan_2dfan8moonmark17render__toc__list(entries, pos, level) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "<ul>\n");
  const i = new _M0TPB8MutLocalGiE(pos);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(entries)) {
      const e = _M0MPC15array5Array2atGUiiEE(entries, i.val);
      if (e.level < level) {
        break;
      }
      if (e.level > level) {
        break;
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li><a href=\"#${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(e.anchor)}\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(e.text)}</a>`);
      if ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(entries) && _M0MPC15array5Array2atGUiiEE(entries, i.val + 1 | 0).level > level) {
        let child_html;
        let next;
        _L: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark17render__toc__list(entries, i.val + 1 | 0, _M0MPC15array5Array2atGUiiEE(entries, i.val + 1 | 0).level);
          const _child_html = _bind._0;
          const _next = _bind._1;
          child_html = _child_html;
          next = _next;
          break _L;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, `\n${child_html}`);
        i.val = next;
      } else {
        i.val = i.val + 1 | 0;
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "</li>\n");
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "</ul>\n");
  return { _0: _M0MPB13StringBuilder10to__string(sb), _1: i.val };
}
function _M0FP212yuxuan_2dfan8moonmark11render__toc(entries) {
  if (_M0MPC15array5Array6lengthGUiiEE(entries) === 0) {
    return "";
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(entries)) {
      let html;
      let next;
      _L: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark17render__toc__list(entries, i.val, _M0MPC15array5Array2atGUiiEE(entries, i.val).level);
        const _html = _bind._0;
        const _next = _bind._1;
        html = _html;
        next = _next;
        break _L;
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, html);
      i.val = next;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark21render__toc__markdown(entries) {
  if (_M0MPC15array5Array6lengthGUiiEE(entries) === 0) {
    return "";
  }
  const min_level = new _M0TPB8MutLocalGiE(7);
  const _bind = entries.len;
  const _bind$2 = entries.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = _bind$2[_];
      if (e.level < min_level.val) {
        min_level.val = e.level;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind$3 = entries.len;
  const _bind$4 = entries.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = _bind$4[_];
      const k = new _M0TPB8MutLocalGiE(min_level.val);
      while (true) {
        if (k.val < e.level) {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "  ");
          k.val = k.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `- [${e.text}](#${e.anchor})\n`);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark4hex2(n) {
  const digits = _M0MPC16string6String9to__array("0123456789ABCDEF");
  const hi = _M0MPC15array5Array2atGcE(digits, n >> 4 & 15);
  const lo = _M0MPC15array5Array2atGcE(digits, n & 15);
  const _bind = [hi, lo];
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(_bind, 0, 2));
}
function _M0FP212yuxuan_2dfan8moonmark12json__escape(s) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = _M0MPC16string6String9to__array(s);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      const cp = c;
      if (c === 34) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\\"");
      } else {
        if (c === 92) {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\\\");
        } else {
          if (c === 10) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\n");
          } else {
            if (c === 13) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\r");
            } else {
              if (c === 9) {
                _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\t");
              } else {
                if (cp < 32) {
                  _M0IPB13StringBuilderPB6Logger13write__string(sb, `\\u00${_M0FP212yuxuan_2dfan8moonmark4hex2(cp)}`);
                } else {
                  _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
                }
              }
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark11stream__new(opts) {
  return new _M0TP212yuxuan_2dfan8moonmark6Stream("", opts);
}
function _M0FP212yuxuan_2dfan8moonmark12gfm__options() {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(true, true, true, true, true, true, true, false, false, false, false, false);
}
function _M0FP212yuxuan_2dfan8moonmark20is__blank__raw__line(line) {
  const _bind = line.len;
  const _bind$2 = line.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c !== 32 && (c !== 9 && c !== 13)) {
        return false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark18try__footnote__def(line, indent) {
  const p = indent;
  if ((p + 1 | 0) >= _M0MPC15array5Array6lengthGcE(line) || (_M0MPC15array5Array2atGcE(line, p) !== 91 || _M0MPC15array5Array2atGcE(line, p + 1 | 0) !== 94)) {
    return undefined;
  }
  const q = new _M0TPB8MutLocalGiE(p + 2 | 0);
  while (true) {
    if (q.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, q.val) !== 93) {
      if (_M0MPC15array5Array2atGcE(line, q.val) === 10) {
        return undefined;
      }
      q.val = q.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (q.val >= _M0MPC15array5Array6lengthGcE(line) || q.val === (p + 2 | 0)) {
    return undefined;
  }
  const label = _M0FP212yuxuan_2dfan8moonmark10sub__chars(line, p + 2 | 0, q.val);
  if ((q.val + 1 | 0) >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, q.val + 1 | 0) !== 58) {
    return undefined;
  }
  const r = new _M0TPB8MutLocalGiE(q.val + 2 | 0);
  while (true) {
    if (r.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, r.val) === 32) {
      r.val = r.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: label, _1: _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, r.val, _M0MPC15array5Array6lengthGcE(line))) };
}
function _M0FP212yuxuan_2dfan8moonmark18extract__footnotes(input) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(input);
  const _bind = [];
  const defs = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined);
  const keep = new _M0TPB5ArrayGRPB5ArrayGcEE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, i.val);
      const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
      const def = indent <= 3 ? _M0FP212yuxuan_2dfan8moonmark18try__footnote__def(line, indent) : undefined;
      let label;
      let body;
      _L: {
        _L$2: {
          if (def === undefined) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(keep, line);
            i.val = i.val + 1 | 0;
          } else {
            const _Some = def;
            const _x = _Some;
            const _label = _x._0;
            const _body = _x._1;
            label = _label;
            body = _body;
            break _L$2;
          }
          break _L;
        }
        const full_body = new _M0TPB8MutLocalGsE(body);
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        const pending_blanks = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
            const next = _M0MPC15array5Array2atGUiiEE(lines, j.val);
            if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(next)) {
              pending_blanks.val = pending_blanks.val + 1 | 0;
              j.val = j.val + 1 | 0;
              continue;
            }
            if (_M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(next) >= 2) {
              const b = new _M0TPB8MutLocalGiE(0);
              while (true) {
                if (b.val < pending_blanks.val) {
                  full_body.val = `${full_body.val}\n`;
                  b.val = b.val + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              pending_blanks.val = 0;
              const indent$2 = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(next);
              const strip = indent$2 >= 6 ? 4 : 2;
              full_body.val = `${full_body.val}\n${_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(next, strip, _M0MPC15array5Array6lengthGcE(next)))}`;
              j.val = j.val + 1 | 0;
            } else {
              break;
            }
            continue;
          } else {
            break;
          }
        }
        const key = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(label);
        if (!_M0MPB3Map8containsGssE(defs, key)) {
          _M0MPB3Map3setGssE(defs, key, full_body.val);
        }
        i.val = j.val - pending_blanks.val | 0;
      }
      continue;
    } else {
      break;
    }
  }
  const out = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(keep)) {
      if (k.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(out, "\n");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(out, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0MPC15array5Array2atGUiiEE(keep, k.val)));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const input_chars = _M0MPC16string6String9to__array(input);
  if (_M0MPC15array5Array6lengthGcE(input_chars) > 0 && _M0MPC15array5Array2atGcE(input_chars, _M0MPC15array5Array6lengthGcE(input_chars) - 1 | 0) === 10) {
    _M0IPB13StringBuilderPB6Logger13write__string(out, "\n");
  }
  return { _0: _M0MPB13StringBuilder10to__string(out), _1: defs };
}
function _M0FP212yuxuan_2dfan8moonmark11fence__open(line) {
  const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return undefined;
  }
  const c = _M0MPC15array5Array2atGcE(line, indent);
  if (c !== 96 && c !== 126) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(indent);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, k.val) === c) {
      n.val = n.val + 1 | 0;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n.val < 3) {
    return undefined;
  }
  return { _0: c, _1: n.val };
}
function _M0FP212yuxuan_2dfan8moonmark16is__fence__close(line, ch, len) {
  const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return false;
  }
  if (_M0MPC15array5Array2atGcE(line, indent) !== ch) {
    return false;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(indent);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, k.val) === ch) {
      n.val = n.val + 1 | 0;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n.val < len) {
    return false;
  }
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, k.val) !== 32 && _M0MPC15array5Array2atGcE(line, k.val) !== 9) {
        return false;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP212yuxuan_2dfan8moonmark20find__close__bracket(line, start) {
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, i.val) === 92 && (i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line)) {
        i.val = i.val + 2 | 0;
        continue;
      }
      if (_M0MPC15array5Array2atGcE(line, i.val) === 93) {
        return i.val;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark19check__bracket__use(line, i, refs, defs) {
  if ((i + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, i + 1 | 0) === 94) {
    let d;
    _L: {
      if (defs === undefined) {
        return false;
      } else {
        const _Some = defs;
        const _d = _Some;
        d = _d;
        break _L;
      }
    }
    let end;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark20find__close__bracket(line, i + 2 | 0);
      if (_bind === undefined) {
        return false;
      } else {
        const _Some = _bind;
        const _end = _Some;
        end = _end;
        break _L$2;
      }
    }
    const label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, i + 2 | 0, end));
    const _bind = _M0MPB3Map3getGssE(d, label);
    return _bind === undefined;
  } else {
    let end;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark20find__close__bracket(line, i + 1 | 0);
      if (_bind === undefined) {
        return false;
      } else {
        const _Some = _bind;
        const _end = _Some;
        end = _end;
        break _L;
      }
    }
    if ((end + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, end + 1 | 0) === 91) {
      let end2;
      _L$2: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark20find__close__bracket(line, end + 2 | 0);
        if (_bind === undefined) {
          return false;
        } else {
          const _Some = _bind;
          const _end2 = _Some;
          end2 = _end2;
          break _L$2;
        }
      }
      const label = end2 === (end + 2 | 0) ? _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, i + 1 | 0, end))) : _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, end + 2 | 0, end2)));
      let r;
      _L$3: {
        if (refs === undefined) {
          return false;
        } else {
          const _Some = refs;
          const _r = _Some;
          r = _r;
          break _L$3;
        }
      }
      const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark7LinkRefE(r, label);
      return _bind === undefined;
    } else {
      return false;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark30line__has__unresolved__forward(line, refs, defs) {
  const i = new _M0TPB8MutLocalGiE(0);
  const in_code = new _M0TPB8MutLocalGbE(false);
  const code_len = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      const c = _M0MPC15array5Array2atGcE(line, i.val);
      if (c === 96) {
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, j.val) === 96) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const run = j.val - i.val | 0;
        if (in_code.val) {
          if (run === code_len.val) {
            in_code.val = false;
            code_len.val = 0;
          }
        } else {
          in_code.val = true;
          code_len.val = run;
        }
        i.val = j.val;
        continue;
      }
      if (in_code.val) {
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 92 && (i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(line)) {
        i.val = i.val + 2 | 0;
        continue;
      }
      if (c === 91) {
        if (_M0FP212yuxuan_2dfan8moonmark19check__bracket__use(line, i.val, refs, defs)) {
          return true;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark24has__unresolved__forward(prefix, refs, defs) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(prefix);
  const fence_ch = new _M0TPB8MutLocalGcE(96);
  const fence_len = new _M0TPB8MutLocalGiE(0);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const line = _bind$2[_];
      _L: {
        if (fence_len.val > 0) {
          if (_M0FP212yuxuan_2dfan8moonmark16is__fence__close(line, fence_ch.val, fence_len.val)) {
            fence_len.val = 0;
          }
          break _L;
        }
        let ch;
        let n;
        _L$2: {
          _L$3: {
            const _bind$3 = _M0FP212yuxuan_2dfan8moonmark11fence__open(line);
            if (_bind$3 === undefined) {
            } else {
              const _Some = _bind$3;
              const _x = _Some;
              const _ch = _x._0;
              const _n = _x._1;
              ch = _ch;
              n = _n;
              break _L$3;
            }
            break _L$2;
          }
          fence_ch.val = ch;
          fence_len.val = n;
          break _L;
        }
        if (_M0FP212yuxuan_2dfan8moonmark30line__has__unresolved__forward(line, refs, defs)) {
          return true;
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP212yuxuan_2dfan8moonmark30has__unresolved__footnote__ref(prefix, defs) {
  return _M0FP212yuxuan_2dfan8moonmark24has__unresolved__forward(prefix, undefined, defs);
}
function _M0FP212yuxuan_2dfan8moonmark25has__unresolved__ref__use(prefix, refs) {
  return _M0FP212yuxuan_2dfan8moonmark24has__unresolved__forward(prefix, refs, undefined);
}
function _M0FP212yuxuan_2dfan8moonmark33prefix__ends__with__closed__fence(prefix) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(prefix);
  const fence_ch = new _M0TPB8MutLocalGcE(96);
  const fence_len = new _M0TPB8MutLocalGiE(0);
  const last_close = new _M0TPB8MutLocalGiE(-1);
  const last_nonblank = new _M0TPB8MutLocalGiE(-1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, i.val);
      if (!_M0FP212yuxuan_2dfan8moonmark20is__blank__raw__line(line)) {
        last_nonblank.val = i.val;
      }
      if (fence_len.val > 0) {
        if (_M0FP212yuxuan_2dfan8moonmark16is__fence__close(line, fence_ch.val, fence_len.val)) {
          fence_len.val = 0;
          last_close.val = i.val;
        }
      } else {
        let ch;
        let n;
        _L: {
          _L$2: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark11fence__open(line);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _x = _Some;
              const _ch = _x._0;
              const _n = _x._1;
              ch = _ch;
              n = _n;
              break _L$2;
            }
            break _L;
          }
          fence_ch.val = ch;
          fence_len.val = n;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return fence_len.val === 0 && last_close.val === last_nonblank.val;
}
function _M0FP212yuxuan_2dfan8moonmark11align__attr(align) {
  switch (align) {
    case 1: {
      return " align=\"left\"";
    }
    case 2: {
      return " align=\"center\"";
    }
    case 3: {
      return " align=\"right\"";
    }
    default: {
      return "";
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark19is__disallowed__tag(name) {
  const lower = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark12ascii__lower(name));
  return lower === "title" || (lower === "textarea" || (lower === "style" || (lower === "xmp" || (lower === "iframe" || (lower === "noembed" || (lower === "noframes" || (lower === "script" || lower === "plaintext")))))));
}
function _M0FP212yuxuan_2dfan8moonmark24filter__disallowed__html(chars) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 60) {
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        if (j.val < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, j.val) === 47) {
          j.val = j.val + 1 | 0;
        }
        const k = new _M0TPB8MutLocalGiE(j.val);
        while (true) {
          if (k.val < _M0MPC15array5Array6lengthGcE(chars) && _M0FP212yuxuan_2dfan8moonmark9is__alpha(_M0MPC15array5Array2atGcE(chars, k.val))) {
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (k.val > j.val && _M0FP212yuxuan_2dfan8moonmark19is__disallowed__tag(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, j.val, k.val))) {
          _M0FP212yuxuan_2dfan8moonmark11push__chars(out, _M0MPC16string6String9to__array("&lt;"));
          i.val = i.val + 1 | 0;
          continue;
        }
      }
      _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(chars, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(out);
}
function _M0FP212yuxuan_2dfan8moonmark22is__highlight__keyword(word, lang) {
  let list;
  switch (lang) {
    case "moonbit": {
      list = " and as break catch continue derive else enum extern false fn for if impl in is let loop match mut not or pub return struct test trait true try type use where while with async await throw ";
      break;
    }
    case "javascript": {
      list = " async await break case catch class const continue debugger default delete do else export extends false finally for function if import in instanceof let new null of return static super switch this throw true try typeof var void while with yield get set ";
      break;
    }
    case "python": {
      list = " and as assert async await break class continue def del elif else except False finally for from global if import in is lambda None nonlocal not or pass raise return True try while with yield ";
      break;
    }
    case "go": {
      list = " break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var ";
      break;
    }
    case "rust": {
      list = " as async await break const continue crate dyn else enum extern false fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true type unsafe use where while ";
      break;
    }
    case "java": {
      list = " abstract assert boolean break byte case catch char class const continue default do double else enum extends final finally float for goto if implements import instanceof int interface long native new package private protected public return short static strictfp super switch synchronized this throw throws transient try void volatile while var record sealed permits yield true false null ";
      break;
    }
    case "css": {
      list = " color background background-color border margin padding display flex grid position top left right bottom width height font font-size font-weight font-family line-height text-align text-decoration border-radius box-shadow opacity cursor overflow z-index float clear content transition transform animation align-items justify-content media import charset supports keyframes font-face page namespace ";
      break;
    }
    case "html": {
      list = " html head body title meta link script style div span p a img ul ol li table tr td th thead tbody form input button select option textarea label header footer nav main section article aside h1 h2 h3 h4 h5 h6 br hr pre code em strong b i u small sub sup ";
      break;
    }
    default: {
      list = "";
    }
  }
  const _bind = ` ${word} `;
  return _M0MPC16string6String8contains(list, new _M0TPC16string10StringView(_bind, 0, _bind.length));
}
function _M0FP212yuxuan_2dfan8moonmark16is__ident__start(c) {
  return c >= 97 && c <= 122 || (c >= 65 && c <= 90 || c === 95);
}
function _M0FP212yuxuan_2dfan8moonmark15is__ident__char(c) {
  return _M0FP212yuxuan_2dfan8moonmark16is__ident__start(c) || c >= 48 && c <= 57;
}
function _M0FP212yuxuan_2dfan8moonmark20write__escaped__char(sb, c) {
  switch (c) {
    case 38: {
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "&amp;");
      return;
    }
    case 60: {
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "&lt;");
      return;
    }
    case 62: {
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "&gt;");
      return;
    }
    default: {
      _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark14write__escaped(sb, chars) {
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      _M0FP212yuxuan_2dfan8moonmark20write__escaped__char(sb, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark11write__span(sb, cls, chars) {
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `<span class=\"${cls}\">`);
  _M0FP212yuxuan_2dfan8moonmark14write__escaped(sb, chars);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "</span>");
}
function _M0FP212yuxuan_2dfan8moonmark15highlight__code(code, lang) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(code)) {
      const c = _M0MPC15array5Array2atGcE(code, i.val);
      if (lang === "html" && (c === 60 && ((i.val + 3 | 0) < _M0MPC15array5Array6lengthGcE(code) && (_M0MPC15array5Array2atGcE(code, i.val + 1 | 0) === 33 && (_M0MPC15array5Array2atGcE(code, i.val + 2 | 0) === 45 && _M0MPC15array5Array2atGcE(code, i.val + 3 | 0) === 45))))) {
        const j = new _M0TPB8MutLocalGiE(i.val + 4 | 0);
        while (true) {
          if ((j.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(code) && !(_M0MPC15array5Array2atGcE(code, j.val) === 45 && (_M0MPC15array5Array2atGcE(code, j.val + 1 | 0) === 45 && _M0MPC15array5Array2atGcE(code, j.val + 2 | 0) === 62))) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if ((j.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(code)) {
          j.val = j.val + 3 | 0;
        } else {
          j.val = _M0MPC15array5Array6lengthGcE(code);
        }
        _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-c", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        i.val = j.val;
        continue;
      }
      if (c === 47 && ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(code) && (_M0MPC15array5Array2atGcE(code, i.val + 1 | 0) === 47 && (lang === "moonbit" || (lang === "javascript" || (lang === "go" || (lang === "rust" || lang === "java")))))) || c === 35 && lang === "python") {
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGcE(code) && _M0MPC15array5Array2atGcE(code, j.val) !== 10) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-c", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        i.val = j.val;
        continue;
      }
      if (c === 47 && ((i.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(code) && (_M0MPC15array5Array2atGcE(code, i.val + 1 | 0) === 42 && (lang === "moonbit" || (lang === "javascript" || (lang === "go" || (lang === "rust" || (lang === "java" || lang === "css")))))))) {
        const j = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
        while (true) {
          if ((j.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(code) && !(_M0MPC15array5Array2atGcE(code, j.val) === 42 && _M0MPC15array5Array2atGcE(code, j.val + 1 | 0) === 47)) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if ((j.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(code)) {
          j.val = j.val + 2 | 0;
        } else {
          j.val = _M0MPC15array5Array6lengthGcE(code);
        }
        _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-c", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        i.val = j.val;
        continue;
      }
      if (c === 34 || (c === 39 || c === 96 && lang === "javascript")) {
        const quote = c;
        const triple = lang === "python" && ((i.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(code) && (_M0MPC15array5Array2atGcE(code, i.val + 1 | 0) === quote && _M0MPC15array5Array2atGcE(code, i.val + 2 | 0) === quote));
        const skip = triple ? 3 : 1;
        const j = new _M0TPB8MutLocalGiE(i.val + skip | 0);
        const closed = new _M0TPB8MutLocalGbE(false);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGcE(code)) {
            if (_M0MPC15array5Array2atGcE(code, j.val) === 92 && (j.val + 1 | 0) < _M0MPC15array5Array6lengthGcE(code)) {
              j.val = j.val + 2 | 0;
              continue;
            }
            if (triple) {
              if ((j.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(code) && (_M0MPC15array5Array2atGcE(code, j.val) === quote && (_M0MPC15array5Array2atGcE(code, j.val + 1 | 0) === quote && _M0MPC15array5Array2atGcE(code, j.val + 2 | 0) === quote))) {
                j.val = j.val + 3 | 0;
                closed.val = true;
                break;
              }
            } else {
              if (_M0MPC15array5Array2atGcE(code, j.val) === quote) {
                j.val = j.val + 1 | 0;
                closed.val = true;
                break;
              } else {
                if (_M0MPC15array5Array2atGcE(code, j.val) === 10 && !triple) {
                  break;
                }
              }
            }
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        closed.val;
        _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-s", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        i.val = j.val;
        continue;
      }
      if (c >= 48 && c <= 57) {
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGcE(code)) {
            const d = _M0MPC15array5Array2atGcE(code, j.val);
            if (d >= 48 && d <= 57 || (d >= 97 && d <= 122 || (d >= 65 && d <= 90 || (d === 46 || d === 95)))) {
              j.val = j.val + 1 | 0;
            } else {
              break;
            }
            continue;
          } else {
            break;
          }
        }
        _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-n", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        i.val = j.val;
        continue;
      }
      if (_M0FP212yuxuan_2dfan8moonmark16is__ident__start(c)) {
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGcE(code) && (_M0FP212yuxuan_2dfan8moonmark15is__ident__char(_M0MPC15array5Array2atGcE(code, j.val)) || lang === "css" && _M0MPC15array5Array2atGcE(code, j.val) === 45)) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const word = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        if (_M0FP212yuxuan_2dfan8moonmark22is__highlight__keyword(word, lang)) {
          _M0FP212yuxuan_2dfan8moonmark11write__span(sb, "tok-k", _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        } else {
          _M0FP212yuxuan_2dfan8moonmark14write__escaped(sb, _M0FP212yuxuan_2dfan8moonmark10sub__chars(code, i.val, j.val));
        }
        i.val = j.val;
        continue;
      }
      _M0FP212yuxuan_2dfan8moonmark20write__escaped__char(sb, c);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark17info__first__word(info) {
  const chars = _M0MPC16string6String9to__array(info);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, i.val) !== 32 && _M0MPC15array5Array2atGcE(chars, i.val) !== 9)) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, 0, i.val));
}
function _M0FP212yuxuan_2dfan8moonmark19highlight__language(info) {
  const word = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark12ascii__lower(_M0MPC16string6String9to__array(_M0FP212yuxuan_2dfan8moonmark17info__first__word(info))));
  if (word === "moonbit" || (word === "moon" || word === "mbt")) {
    return "moonbit";
  }
  if (word === "javascript" || word === "js") {
    return "javascript";
  }
  if (word === "python" || word === "py") {
    return "python";
  }
  if (word === "go" || word === "golang") {
    return "go";
  }
  if (word === "rust" || word === "rs") {
    return "rust";
  }
  if (word === "java") {
    return "java";
  }
  if (word === "css") {
    return "css";
  }
  if (word === "html" || word === "htm") {
    return "html";
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark22highlight__code__block(content, info) {
  let lang;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19highlight__language(info);
    if (_bind === undefined) {
      return _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(content);
    } else {
      const _Some = _bind;
      const _lang = _Some;
      lang = _lang;
      break _L;
    }
  }
  return _M0FP212yuxuan_2dfan8moonmark15highlight__code(content, lang);
}
function _M0FP212yuxuan_2dfan8moonmark19is__ascii__hexdigit(c) {
  return c >= 48 && c <= 57 || (c >= 97 && c <= 102 || c >= 65 && c <= 70);
}
function _M0FP212yuxuan_2dfan8moonmark13is__url__safe(c) {
  if (_M0FP212yuxuan_2dfan8moonmark9is__alnum(c)) {
    return true;
  } else {
    let _tmp;
    switch (c) {
      case 45: {
        _tmp = true;
        break;
      }
      case 95: {
        _tmp = true;
        break;
      }
      case 46: {
        _tmp = true;
        break;
      }
      case 33: {
        _tmp = true;
        break;
      }
      case 126: {
        _tmp = true;
        break;
      }
      case 42: {
        _tmp = true;
        break;
      }
      case 39: {
        _tmp = true;
        break;
      }
      case 40: {
        _tmp = true;
        break;
      }
      case 41: {
        _tmp = true;
        break;
      }
      case 59: {
        _tmp = true;
        break;
      }
      case 47: {
        _tmp = true;
        break;
      }
      case 63: {
        _tmp = true;
        break;
      }
      case 58: {
        _tmp = true;
        break;
      }
      case 64: {
        _tmp = true;
        break;
      }
      case 38: {
        _tmp = true;
        break;
      }
      case 61: {
        _tmp = true;
        break;
      }
      case 43: {
        _tmp = true;
        break;
      }
      case 36: {
        _tmp = true;
        break;
      }
      case 44: {
        _tmp = true;
        break;
      }
      case 35: {
        _tmp = true;
        break;
      }
      default: {
        _tmp = false;
      }
    }
    return _tmp;
  }
}
function _M0FP212yuxuan_2dfan8moonmark11escape__url(dest) {
  const chars = _M0MPC16string6String9to__array(dest);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 37 && ((i.val + 2 | 0) < _M0MPC15array5Array6lengthGcE(chars) && (_M0FP212yuxuan_2dfan8moonmark19is__ascii__hexdigit(_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0)) && _M0FP212yuxuan_2dfan8moonmark19is__ascii__hexdigit(_M0MPC15array5Array2atGcE(chars, i.val + 2 | 0))))) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 37);
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0));
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(chars, i.val + 2 | 0));
        i.val = i.val + 3 | 0;
      } else {
        if (_M0FP212yuxuan_2dfan8moonmark13is__url__safe(c)) {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
          i.val = i.val + 1 | 0;
        } else {
          const cp = c;
          if (cp < 128) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(cp)}`);
          } else {
            if (cp < 2048) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(192 | cp >> 6)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
            } else {
              if (cp < 65536) {
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(224 | cp >> 12)}`);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 6 & 63)}`);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
              } else {
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(240 | cp >> 18)}`);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 12 & 63)}`);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 6 & 63)}`);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
              }
            }
          }
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  const encoded = _M0MPB13StringBuilder10to__string(sb);
  const out = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = _M0MPC16string6String9to__array(encoded);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      if (c === 38) {
        _M0IPB13StringBuilderPB6Logger13write__string(out, "&amp;");
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(out, c);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(out);
}
function _M0FP212yuxuan_2dfan8moonmark24footnote__label__encoded(label) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = _M0MPC16string6String9to__array(label);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      if (_M0FP212yuxuan_2dfan8moonmark13is__url__safe(c) && c !== 38) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
      } else {
        const cp = c;
        if (cp < 128) {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(cp)}`);
        } else {
          if (cp < 2048) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(192 | cp >> 6)}`);
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
          } else {
            if (cp < 65536) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(224 | cp >> 12)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 6 & 63)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
            } else {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(240 | cp >> 18)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 12 & 63)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp >> 6 & 63)}`);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `%${_M0FP212yuxuan_2dfan8moonmark4hex2(128 | cp & 63)}`);
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark18is__dangerous__url(dest) {
  const chars = _M0MPC16string6String9to__array(dest);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(chars)) {
      _M0MPC15array5Array3setGcE(chars, k.val, _M0MPC14char4Char20to__ascii__lowercase(_M0MPC15array5Array2atGcE(chars, k.val)));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, i.val) <= 32) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const scheme = new _M0TPB5ArrayGcE([], 0);
  const j = new _M0TPB8MutLocalGiE(i.val);
  while (true) {
    if (j.val < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, j.val) !== 58 && _M0MPC15array5Array6lengthGcE(scheme) < 12)) {
      _M0MPC15array5Array4pushGcE(scheme, _M0MPC15array5Array2atGcE(chars, j.val));
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (j.val >= _M0MPC15array5Array6lengthGcE(chars) || _M0MPC15array5Array2atGcE(chars, j.val) !== 58) {
    return false;
  }
  const s = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(scheme);
  return s === "javascript" || (s === "data" || s === "vbscript");
}
function _M0FP212yuxuan_2dfan8moonmark14render__inline(nodes, r) {
  const _bind = nodes.len;
  const _bind$2 = nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const n = _bind$2[_];
      let label;
      _L: {
        _L$2: {
          let chars;
          _L$3: {
            _L$4: {
              let chars$2;
              _L$5: {
                _L$6: {
                  let children;
                  _L$7: {
                    _L$8: {
                      let children$2;
                      _L$9: {
                        _L$10: {
                          let children$3;
                          _L$11: {
                            _L$12: {
                              let chars$3;
                              _L$13: {
                                _L$14: {
                                  let dest;
                                  let children$4;
                                  let title;
                                  _L$15: {
                                    _L$16: {
                                      let dest$2;
                                      let children$5;
                                      let title$2;
                                      _L$17: {
                                        _L$18: {
                                          let children$6;
                                          _L$19: {
                                            _L$20: {
                                              let children$7;
                                              _L$21: {
                                                _L$22: {
                                                  let chars$4;
                                                  _L$23: {
                                                    _L$24: {
                                                      let chars$5;
                                                      _L$25: {
                                                        _L$26: {
                                                          switch (n.$tag) {
                                                            case 0: {
                                                              const _Text = n;
                                                              const _chars = _Text._0;
                                                              chars$5 = _chars;
                                                              break _L$26;
                                                            }
                                                            case 1: {
                                                              const _Code = n;
                                                              const _chars$2 = _Code._0;
                                                              chars$4 = _chars$2;
                                                              break _L$24;
                                                            }
                                                            case 2: {
                                                              const _Emph = n;
                                                              const _children = _Emph._0;
                                                              children$7 = _children;
                                                              break _L$22;
                                                            }
                                                            case 3: {
                                                              const _Strong = n;
                                                              const _children$2 = _Strong._0;
                                                              children$6 = _children$2;
                                                              break _L$20;
                                                            }
                                                            case 4: {
                                                              const _Link = n;
                                                              const _children$3 = _Link._0;
                                                              const _dest = _Link._1;
                                                              const _title = _Link._2;
                                                              dest$2 = _dest;
                                                              children$5 = _children$3;
                                                              title$2 = _title;
                                                              break _L$18;
                                                            }
                                                            case 5: {
                                                              const _Image = n;
                                                              const _children$4 = _Image._0;
                                                              const _dest$2 = _Image._1;
                                                              const _title$2 = _Image._2;
                                                              dest = _dest$2;
                                                              children$4 = _children$4;
                                                              title = _title$2;
                                                              break _L$16;
                                                            }
                                                            case 6: {
                                                              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<br />\n");
                                                              break;
                                                            }
                                                            case 7: {
                                                              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "\n");
                                                              break;
                                                            }
                                                            case 8: {
                                                              const _Html = n;
                                                              const _chars$3 = _Html._0;
                                                              chars$3 = _chars$3;
                                                              break _L$14;
                                                            }
                                                            case 10: {
                                                              const _Strikethrough = n;
                                                              const _children$5 = _Strikethrough._0;
                                                              children$3 = _children$5;
                                                              break _L$12;
                                                            }
                                                            case 12: {
                                                              const _Subscript = n;
                                                              const _children$6 = _Subscript._0;
                                                              children$2 = _children$6;
                                                              break _L$10;
                                                            }
                                                            case 13: {
                                                              const _Superscript = n;
                                                              const _children$7 = _Superscript._0;
                                                              children = _children$7;
                                                              break _L$8;
                                                            }
                                                            case 14: {
                                                              const _MathInline = n;
                                                              const _chars$4 = _MathInline._0;
                                                              chars$2 = _chars$4;
                                                              break _L$6;
                                                            }
                                                            case 15: {
                                                              const _MathDisplay = n;
                                                              const _chars$5 = _MathDisplay._0;
                                                              chars = _chars$5;
                                                              break _L$4;
                                                            }
                                                            case 11: {
                                                              const _FootnoteRef = n;
                                                              const _label = _FootnoteRef._0;
                                                              label = _label;
                                                              break _L$2;
                                                            }
                                                          }
                                                          break _L$25;
                                                        }
                                                        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars$5));
                                                      }
                                                      break _L$23;
                                                    }
                                                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<code>");
                                                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars$4));
                                                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</code>");
                                                  }
                                                  break _L$21;
                                                }
                                                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<em>");
                                                _M0FP212yuxuan_2dfan8moonmark14render__inline(children$7, r);
                                                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</em>");
                                              }
                                              break _L$19;
                                            }
                                            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<strong>");
                                            _M0FP212yuxuan_2dfan8moonmark14render__inline(children$6, r);
                                            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</strong>");
                                          }
                                          break _L$17;
                                        }
                                        const _bind$3 = r.stats;
                                        _bind$3.links = _bind$3.links + 1 | 0;
                                        if (r.strip_html && _M0FP212yuxuan_2dfan8moonmark18is__dangerous__url(dest$2)) {
                                          _M0FP212yuxuan_2dfan8moonmark14render__inline(children$5, r);
                                        } else {
                                          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<a href=\"${_M0FP212yuxuan_2dfan8moonmark11escape__url(dest$2)}\"`);
                                          if (_M0IP016_24default__implPB2Eq10not__equalGsE(title$2, "")) {
                                            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, ` title=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(title$2)}\"`);
                                          }
                                          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, ">");
                                          _M0FP212yuxuan_2dfan8moonmark14render__inline(children$5, r);
                                          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</a>");
                                        }
                                      }
                                      break _L$15;
                                    }
                                    const _bind$3 = r.stats;
                                    _bind$3.images = _bind$3.images + 1 | 0;
                                    const alt = _M0FP212yuxuan_2dfan8moonmark13label__string(children$4, 0);
                                    if (r.strip_html && _M0FP212yuxuan_2dfan8moonmark18is__dangerous__url(dest)) {
                                      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(alt));
                                    } else {
                                      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<img src=\"${_M0FP212yuxuan_2dfan8moonmark11escape__url(dest)}\" alt=\"${_M0FP212yuxuan_2dfan8moonmark19escape__text__chars(alt)}\"`);
                                      if (_M0IP016_24default__implPB2Eq10not__equalGsE(title, "")) {
                                        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, ` title=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(title)}\"`);
                                      }
                                      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, " />");
                                    }
                                  }
                                  break _L$13;
                                }
                                if (r.strip_html) {
                                  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars$3));
                                } else {
                                  if (r.opts.tagfilter) {
                                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark24filter__disallowed__html(chars$3));
                                  } else {
                                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars$3));
                                  }
                                }
                              }
                              break _L$11;
                            }
                            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<del>");
                            _M0FP212yuxuan_2dfan8moonmark14render__inline(children$3, r);
                            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</del>");
                          }
                          break _L$9;
                        }
                        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<sub>");
                        _M0FP212yuxuan_2dfan8moonmark14render__inline(children$2, r);
                        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</sub>");
                      }
                      break _L$7;
                    }
                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<sup>");
                    _M0FP212yuxuan_2dfan8moonmark14render__inline(children, r);
                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</sup>");
                  }
                  break _L$5;
                }
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<span class=\"math-inline\">");
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars$2));
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</span>");
              }
              break _L$3;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<span class=\"math-display\">");
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(chars));
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</span>");
          }
          break _L;
        }
        const num = new _M0TPB8MutLocalGiE(-1);
        const k = new _M0TPB8MutLocalGiE(0);
        while (true) {
          if (k.val < _M0MPC15array5Array6lengthGUiiEE(r.footnote_order)) {
            if (_M0MPC15array5Array2atGUiiEE(r.footnote_order, k.val) === label) {
              num.val = k.val + 1 | 0;
            }
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (num.val < 0) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(r.footnote_order, label);
          num.val = _M0MPC15array5Array6lengthGUiiEE(r.footnote_order);
        }
        const occ = new _M0TPB8MutLocalGiE(1);
        let c;
        _L$3: {
          _L$4: {
            const _bind$3 = _M0MPB3Map3getGsiE(r.footnote_counts, label);
            if (_bind$3 === undefined) {
            } else {
              const _Some = _bind$3;
              const _c = _Some;
              c = _c;
              break _L$4;
            }
            break _L$3;
          }
          occ.val = c + 1 | 0;
        }
        _M0MPB3Map3setGsiE(r.footnote_counts, label, occ.val);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(r.footnote_ref_labels, label);
        _M0MPC15array5Array4pushGiE(r.footnote_ref_occs, occ.val);
        const enc = _M0FP212yuxuan_2dfan8moonmark24footnote__label__encoded(label);
        const ref_id = `fnref-${enc}${occ.val > 1 ? `-${_M0MPC13int3Int18to__string_2einner(occ.val, 10)}` : ""}`;
        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<sup class=\"footnote-ref\"><a href=\"#fn-${enc}\" id=\"${ref_id}\" data-footnote-ref>${_M0MPC13int3Int18to__string_2einner(num.val, 10)}</a></sup>`);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark19parse__task__marker(text) {
  const p = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (p.val < _M0MPC15array5Array6lengthGcE(text) && (p.val < 3 && _M0MPC15array5Array2atGcE(text, p.val) === 32)) {
      p.val = p.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ((p.val + 2 | 0) >= _M0MPC15array5Array6lengthGcE(text) || (_M0MPC15array5Array2atGcE(text, p.val) !== 91 || _M0MPC15array5Array2atGcE(text, p.val + 2 | 0) !== 93)) {
    return undefined;
  }
  const _bind = _M0MPC15array5Array2atGcE(text, p.val + 1 | 0);
  let checked;
  switch (_bind) {
    case 120: {
      checked = true;
      break;
    }
    case 88: {
      checked = true;
      break;
    }
    case 32: {
      checked = false;
      break;
    }
    default: {
      return undefined;
    }
  }
  const rest_start = p.val + 3 | 0;
  if (rest_start < _M0MPC15array5Array6lengthGcE(text) && _M0MPC15array5Array2atGcE(text, rest_start) !== 32) {
    return undefined;
  }
  const rest = rest_start < _M0MPC15array5Array6lengthGcE(text) ? _M0FP212yuxuan_2dfan8moonmark10sub__chars(text, rest_start + 1 | 0, _M0MPC15array5Array6lengthGcE(text)) : new _M0TPB5ArrayGcE([], 0);
  return { _0: checked, _1: rest };
}
function _M0FP212yuxuan_2dfan8moonmark21write__task__checkbox(r, checked) {
  if (checked) {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<input type=\"checkbox\" checked=\"\" disabled=\"\" /> ");
    return;
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<input type=\"checkbox\" disabled=\"\" /> ");
    return;
  }
}
function _M0FP212yuxuan_2dfan8moonmark14render__blocks(blocks, r) {
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      _M0FP212yuxuan_2dfan8moonmark13render__block(b, r);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark13render__block(b, r) {
  const _bind = r.stats;
  _bind.blocks = _bind.blocks + 1 | 0;
  let items;
  let ordered;
  let start;
  let loose;
  _L: {
    let inner;
    _L$2: {
      let content;
      _L$3: {
        let terms;
        let definitions;
        _L$4: {
          let aligns;
          let headers;
          let rows;
          _L$5: {
            let content$2;
            _L$6: {
              let content$3;
              let info;
              _L$7: {
                let text;
                _L$8: {
                  let level;
                  let text$2;
                  _L$9: {
                    switch (b.$tag) {
                      case 0: {
                        const _Heading = b;
                        const _level = _Heading._0;
                        const _text = _Heading._1;
                        level = _level;
                        text$2 = _text;
                        break _L$9;
                      }
                      case 1: {
                        const _Paragraph = b;
                        const _text$2 = _Paragraph._0;
                        text = _text$2;
                        break _L$8;
                      }
                      case 2: {
                        const _CodeBlock = b;
                        const _content = _CodeBlock._0;
                        const _info = _CodeBlock._1;
                        content$3 = _content;
                        info = _info;
                        break _L$7;
                      }
                      case 3: {
                        const _HtmlBlock = b;
                        const _content$2 = _HtmlBlock._0;
                        content$2 = _content$2;
                        break _L$6;
                      }
                      case 7: {
                        const _Table = b;
                        const _headers = _Table._0;
                        const _aligns = _Table._1;
                        const _rows = _Table._2;
                        aligns = _aligns;
                        headers = _headers;
                        rows = _rows;
                        break _L$5;
                      }
                      case 8: {
                        const _DefinitionList = b;
                        const _terms = _DefinitionList._0;
                        const _definitions = _DefinitionList._1;
                        terms = _terms;
                        definitions = _definitions;
                        break _L$4;
                      }
                      case 9: {
                        const _MathBlock = b;
                        const _content$3 = _MathBlock._0;
                        content = _content$3;
                        break _L$3;
                      }
                      case 4: {
                        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<hr />\n");
                        return;
                      }
                      case 5: {
                        const _BlockQuote = b;
                        const _inner = _BlockQuote._0;
                        inner = _inner;
                        break _L$2;
                      }
                      default: {
                        const _List = b;
                        const _ordered = _List._0;
                        const _start = _List._1;
                        const _items = _List._2;
                        const _loose = _List._3;
                        items = _items;
                        ordered = _ordered;
                        start = _start;
                        loose = _loose;
                        break _L;
                      }
                    }
                  }
                  const _bind$2 = r.stats;
                  _bind$2.headings = _bind$2.headings + 1 | 0;
                  const l = _M0MPC13int3Int18to__string_2einner(level, 10);
                  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<h${l}>`);
                  _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text$2, r.refs, r.opts, r.footnote_labels), r);
                  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `</h${l}>\n`);
                  return;
                }
                if (r.tight) {
                  _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, r.refs, r.opts, r.footnote_labels), r);
                  return;
                } else {
                  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<p>");
                  _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, r.refs, r.opts, r.footnote_labels), r);
                  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</p>\n");
                  return;
                }
              }
              const _bind$2 = r.stats;
              _bind$2.code_blocks = _bind$2.code_blocks + 1 | 0;
              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<pre><code");
              const first_word = _M0FP212yuxuan_2dfan8moonmark17info__first__word(info);
              if (_M0IP016_24default__implPB2Eq10not__equalGsE(first_word, "")) {
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, ` class=\"language-${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(first_word)}\"`);
              }
              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, ">");
              if (r.opts.highlight) {
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark22highlight__code__block(content$3, info));
              } else {
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(content$3));
              }
              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</code></pre>\n");
              return;
            }
            if (!r.strip_html) {
              if (r.opts.tagfilter) {
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark24filter__disallowed__html(content$2));
                return;
              } else {
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(content$2));
                return;
              }
            } else {
              return;
            }
          }
          const _bind$2 = r.stats;
          _bind$2.tables = _bind$2.tables + 1 | 0;
          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<table>\n<thead>\n<tr>\n");
          const ci = new _M0TPB8MutLocalGiE(0);
          while (true) {
            if (ci.val < _M0MPC15array5Array6lengthGUiiEE(headers)) {
              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<th${_M0FP212yuxuan_2dfan8moonmark11align__attr(_M0MPC15array5Array2atGiE(aligns, ci.val))}>`);
              _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(_M0MPC15array5Array2atGUiiEE(headers, ci.val), r.refs, r.opts, r.footnote_labels), r);
              _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</th>\n");
              ci.val = ci.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</tr>\n</thead>\n");
          if (_M0MPC15array5Array6lengthGUiiEE(rows) > 0) {
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<tbody>\n");
            const _bind$3 = rows.len;
            const _bind$4 = rows.buf;
            let _tmp = 0;
            while (true) {
              const _ = _tmp;
              if (_ < _bind$3) {
                const row = _bind$4[_];
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<tr>\n");
                const ri = new _M0TPB8MutLocalGiE(0);
                while (true) {
                  if (ri.val < _M0MPC15array5Array6lengthGUiiEE(row)) {
                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<td${_M0FP212yuxuan_2dfan8moonmark11align__attr(_M0MPC15array5Array2atGiE(aligns, ri.val))}>`);
                    _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(_M0MPC15array5Array2atGUiiEE(row, ri.val), r.refs, r.opts, r.footnote_labels), r);
                    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</td>\n");
                    ri.val = ri.val + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
                _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</tr>\n");
                _tmp = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</tbody>\n");
          }
          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</table>\n");
          return;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<dl>\n");
        const _bind$2 = terms.len;
        const _bind$3 = terms.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind$2) {
            const term = _bind$3[_];
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<dt>");
            _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(term, r.refs, r.opts, r.footnote_labels), r);
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</dt>\n");
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$4 = definitions.len;
        const _bind$5 = definitions.buf;
        let _tmp$2 = 0;
        while (true) {
          const _ = _tmp$2;
          if (_ < _bind$4) {
            const definition = _bind$5[_];
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<dd>");
            _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(definition, r.refs, r.opts, r.footnote_labels), r);
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</dd>\n");
            _tmp$2 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</dl>\n");
        return;
      }
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<div class=\"math-display\">");
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, _M0FP212yuxuan_2dfan8moonmark19escape__text__chars(content));
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</div>\n");
      return;
    }
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<blockquote>\n");
    const saved_tight = r.tight;
    r.tight = false;
    _M0FP212yuxuan_2dfan8moonmark14render__blocks(inner, r);
    r.tight = saved_tight;
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</blockquote>\n");
    return;
  }
  if (ordered) {
    if (start !== 1) {
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<ol start=\"${_M0MPC13int3Int18to__string_2einner(start, 10)}\">\n`);
    } else {
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<ol>\n");
    }
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<ul>\n");
  }
  const saved_tight = r.tight;
  r.tight = !loose;
  const _bind$2 = items.len;
  const _bind$3 = items.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const item = _bind$3[_];
      const _bind$4 = r.stats;
      _bind$4.list_items = _bind$4.list_items + 1 | 0;
      _M0FP212yuxuan_2dfan8moonmark18render__list__item(item, loose, r);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  r.tight = saved_tight;
  if (ordered) {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</ol>\n");
    return;
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</ul>\n");
    return;
  }
}
function _M0FP212yuxuan_2dfan8moonmark18render__list__item(item, loose, r) {
  if (_M0MPC15array5Array6lengthGUiiEE(item) === 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<li></li>\n");
    return undefined;
  }
  const blocks = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE([], 0);
  const _bind = item.len;
  const _bind$2 = item.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(blocks, b);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const is_task = new _M0TPB8MutLocalGbE(false);
  const task_checked = new _M0TPB8MutLocalGbE(false);
  if (r.opts.task_lists && _M0MPC15array5Array6lengthGUiiEE(blocks) > 0) {
    let text;
    _L: {
      _L$2: {
        const _bind$3 = _M0MPC15array5Array2atGUiiEE(blocks, 0);
        if (_bind$3.$tag === 1) {
          const _Paragraph = _bind$3;
          const _text = _Paragraph._0;
          text = _text;
          break _L$2;
        }
        break _L;
      }
      let checked;
      let rest;
      _L$3: {
        _L$4: {
          const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19parse__task__marker(text);
          if (_bind$3 === undefined) {
          } else {
            const _Some = _bind$3;
            const _x = _Some;
            const _checked = _x._0;
            const _rest = _x._1;
            checked = _checked;
            rest = _rest;
            break _L$4;
          }
          break _L$3;
        }
        is_task.val = true;
        task_checked.val = checked;
        _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(blocks, 0, new _M0DTP212yuxuan_2dfan8moonmark5Block9Paragraph(rest));
      }
    }
  }
  if (loose) {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<li>\n");
    if (is_task.val) {
      let text;
      _L: {
        _L$2: {
          const _bind$3 = _M0MPC15array5Array2atGUiiEE(blocks, 0);
          if (_bind$3.$tag === 1) {
            const _Paragraph = _bind$3;
            const _text = _Paragraph._0;
            text = _text;
            break _L$2;
          }
          break _L;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<p>");
        _M0FP212yuxuan_2dfan8moonmark21write__task__checkbox(r, task_checked.val);
        _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, r.refs, r.opts, r.footnote_labels), r);
        _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</p>\n");
      }
      const k = new _M0TPB8MutLocalGiE(1);
      while (true) {
        if (k.val < _M0MPC15array5Array6lengthGUiiEE(blocks)) {
          _M0FP212yuxuan_2dfan8moonmark13render__block(_M0MPC15array5Array2atGUiiEE(blocks, k.val), r);
          k.val = k.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</li>\n");
      return undefined;
    }
    const saved_tight = r.tight;
    r.tight = false;
    _M0FP212yuxuan_2dfan8moonmark14render__blocks(blocks, r);
    r.tight = saved_tight;
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</li>\n");
    return undefined;
  }
  const _bind$3 = _M0MPC15array5Array2atGUiiEE(blocks, 0);
  let first_is_para;
  if (_bind$3.$tag === 1) {
    first_is_para = true;
  } else {
    first_is_para = false;
  }
  if (first_is_para) {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<li>");
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<li>\n");
  }
  if (is_task.val) {
    _M0FP212yuxuan_2dfan8moonmark21write__task__checkbox(r, task_checked.val);
  }
  const saved_tight = r.tight;
  r.tight = true;
  const idx = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (idx.val < _M0MPC15array5Array6lengthGUiiEE(blocks)) {
      const b = _M0MPC15array5Array2atGUiiEE(blocks, idx.val);
      let text;
      _L: {
        _L$2: {
          if (b.$tag === 1) {
            const _Paragraph = b;
            const _text = _Paragraph._0;
            text = _text;
            break _L$2;
          } else {
            _M0FP212yuxuan_2dfan8moonmark13render__block(b, r);
          }
          break _L;
        }
        _M0FP212yuxuan_2dfan8moonmark14render__inline(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, r.refs, r.opts, r.footnote_labels), r);
        if (idx.val < (_M0MPC15array5Array6lengthGUiiEE(blocks) - 1 | 0)) {
          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "\n");
        }
      }
      idx.val = idx.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  r.tight = saved_tight;
  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</li>\n");
}
function _M0FP212yuxuan_2dfan8moonmark18footnote__backrefs(r, label) {
  const enc = _M0FP212yuxuan_2dfan8moonmark24footnote__label__encoded(label);
  const num = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(r.footnote_order)) {
      if (_M0MPC15array5Array2atGUiiEE(r.footnote_order, k.val) === label) {
        num.val = k.val + 1 | 0;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = new _M0TPB5ArrayGsE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(r.footnote_ref_labels)) {
      if (_M0MPC15array5Array2atGUiiEE(r.footnote_ref_labels, i.val) === label) {
        const occ = _M0MPC15array5Array2atGiE(r.footnote_ref_occs, i.val);
        const ref_id = `fnref-${enc}${occ > 1 ? `-${_M0MPC13int3Int18to__string_2einner(occ, 10)}` : ""}`;
        const idx = `${_M0MPC13int3Int18to__string_2einner(num.val, 10)}${occ > 1 ? `-${_M0MPC13int3Int18to__string_2einner(occ, 10)}` : ""}`;
        const inner = `↩${occ > 1 ? `<sup class=\"footnote-ref\">${_M0MPC13int3Int18to__string_2einner(occ, 10)}</sup>` : ""}`;
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, `<a href=\"#${ref_id}\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"${idx}\" aria-label=\"Back to reference ${idx}\">${inner}</a>`);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark13join__strings(parts, sep) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(parts)) {
      if (i.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, sep);
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0MPC15array5Array2atGUiiEE(parts, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark26render__footnotes__section(r) {
  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "<section class=\"footnotes\" data-footnotes>\n<ol>\n");
  const idx = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (idx.val < _M0MPC15array5Array6lengthGUiiEE(r.footnote_order)) {
      const label = _M0MPC15array5Array2atGUiiEE(r.footnote_order, idx.val);
      const enc = _M0FP212yuxuan_2dfan8moonmark24footnote__label__encoded(label);
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `<li id=\"fn-${enc}\">\n`);
      let body;
      _L: {
        _L$2: {
          const _bind = _M0MPB3Map3getGssE(r.footnote_defs, label);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _body = _Some;
            body = _body;
            break _L$2;
          }
          break _L;
        }
        const body_opts = new _M0TP212yuxuan_2dfan8moonmark7Options(r.opts.gfm, r.opts.tables, r.opts.strikethrough, r.opts.task_lists, r.opts.autolinks, true, r.opts.tagfilter, r.opts.highlight, r.opts.definition_lists, r.opts.subscript, r.opts.superscript, r.opts.math);
        let body_blocks;
        let body_refs;
        _L$3: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(body, body_opts);
          const _body_blocks = _bind._0;
          const _body_refs = _bind._1;
          body_blocks = _body_blocks;
          body_refs = _body_refs;
          break _L$3;
        }
        const body_sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const body_stats = new _M0TP212yuxuan_2dfan8moonmark5Stats(0, 0, 0, 0, 0, 0, 0);
        const sub = new _M0TP212yuxuan_2dfan8moonmark8Renderer(body_refs, body_sb, body_stats, false, body_opts, r.footnote_defs, r.footnote_labels, r.footnote_order, r.footnote_counts, r.footnote_ref_labels, r.footnote_ref_occs, r.strip_html);
        _M0FP212yuxuan_2dfan8moonmark14render__blocks(body_blocks, sub);
        const body_html = _M0MPB13StringBuilder10to__string(body_sb);
        const backrefs = _M0FP212yuxuan_2dfan8moonmark18footnote__backrefs(r, label);
        const joined = _M0FP212yuxuan_2dfan8moonmark13join__strings(backrefs, " ");
        if (_M0MPC16string6String11has__suffix(body_html, new _M0TPC16string10StringView("</p>\n", 0, 5))) {
          _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `${_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(body_html, 0, body_html.length - 5 | 0))} ${joined}</p>\n`);
        } else {
          if (body_html === "") {
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `${joined}\n`);
          } else {
            _M0IPB13StringBuilderPB6Logger13write__string(r.sb, `${body_html}${joined}\n`);
          }
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</li>\n");
      idx.val = idx.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(r.sb, "</ol>\n</section>\n");
}
function _M0FP212yuxuan_2dfan8moonmark38render__document__stats__with__options(blocks, refs, opts, footnote_defs) {
  const stats = new _M0TP212yuxuan_2dfan8moonmark5Stats(0, 0, 0, 0, 0, 0, 0);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const labels = _M0MPB4Iter9to__arrayGsE(_M0MPB3Map4keysGssE(footnote_defs));
  const _tmp = new _M0TPB5ArrayGsE([], 0);
  const _bind = [];
  const r = new _M0TP212yuxuan_2dfan8moonmark8Renderer(refs, sb, stats, false, opts, footnote_defs, labels, _tmp, _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined), new _M0TPB5ArrayGsE([], 0), new _M0TPB5ArrayGiE([], 0), false);
  _M0FP212yuxuan_2dfan8moonmark14render__blocks(blocks, r);
  if (opts.footnotes && _M0MPC15array5Array6lengthGUiiEE(r.footnote_order) > 0) {
    _M0FP212yuxuan_2dfan8moonmark26render__footnotes__section(r);
  }
  return { _0: _M0MPB13StringBuilder10to__string(sb), _1: stats };
}
function _M0FP212yuxuan_2dfan8moonmark33render__with__options__and__stats(input, opts) {
  if (opts.footnotes) {
    let cleaned;
    let defs;
    _L: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark18extract__footnotes(input);
      const _cleaned = _bind._0;
      const _defs = _bind._1;
      cleaned = _cleaned;
      defs = _defs;
      break _L;
    }
    let blocks;
    let refs;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(cleaned, opts);
      const _blocks = _bind._0;
      const _refs = _bind._1;
      blocks = _blocks;
      refs = _refs;
      break _L$2;
    }
    return _M0FP212yuxuan_2dfan8moonmark38render__document__stats__with__options(blocks, refs, opts, defs);
  }
  let blocks;
  let refs;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(input, opts);
    const _blocks = _bind._0;
    const _refs = _bind._1;
    blocks = _blocks;
    refs = _refs;
    break _L;
  }
  const _bind = [];
  return _M0FP212yuxuan_2dfan8moonmark38render__document__stats__with__options(blocks, refs, opts, _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined));
}
function _M0FP212yuxuan_2dfan8moonmark21render__with__options(input, opts) {
  const _bind = _M0FP212yuxuan_2dfan8moonmark33render__with__options__and__stats(input, opts);
  const _html = _bind._0;
  return _html;
}
function _M0FP212yuxuan_2dfan8moonmark18stream__try__flush(s, prefix, end_pos) {
  let blocks;
  let refs;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(prefix, s.opts);
    const _blocks = _bind._0;
    const _refs = _bind._1;
    blocks = _blocks;
    refs = _refs;
    break _L;
  }
  if (_M0MPC15array5Array6lengthGUiiEE(blocks) === 0) {
    return undefined;
  }
  if (_M0MPB3Map6lengthGssE(refs) > 0) {
    return undefined;
  }
  if (s.opts.footnotes) {
    let defs;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark18extract__footnotes(prefix);
      const _defs = _bind._1;
      defs = _defs;
      break _L$2;
    }
    if (_M0MPB3Map6lengthGssE(defs) > 0) {
      return undefined;
    }
    if (_M0FP212yuxuan_2dfan8moonmark30has__unresolved__footnote__ref(prefix, defs)) {
      return undefined;
    }
  }
  if (_M0FP212yuxuan_2dfan8moonmark25has__unresolved__ref__use(prefix, refs)) {
    return undefined;
  }
  _L$2: {
    _L$3: {
      const _bind = _M0MPC15array5Array2atGUiiEE(blocks, _M0MPC15array5Array6lengthGUiiEE(blocks) - 1 | 0);
      switch (_bind.$tag) {
        case 6: {
          break _L$3;
        }
        case 5: {
          break _L$3;
        }
        case 3: {
          break _L$3;
        }
        case 2: {
          if (!_M0FP212yuxuan_2dfan8moonmark33prefix__ends__with__closed__fence(prefix)) {
            return undefined;
          }
          break;
        }
      }
      break _L$2;
    }
    return undefined;
  }
  const html = _M0FP212yuxuan_2dfan8moonmark21render__with__options(prefix, s.opts);
  const whole = _M0FP212yuxuan_2dfan8moonmark21render__with__options(s.pending, s.opts);
  if (!_M0MPC16string6String11has__prefix(whole, new _M0TPC16string10StringView(html, 0, html.length))) {
    return undefined;
  }
  const all = _M0MPC16string6String9to__array(s.pending);
  s.pending = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(all, end_pos, _M0MPC15array5Array6lengthGcE(all)));
  return html;
}
function _M0FP212yuxuan_2dfan8moonmark13stream__flush(s) {
  const buf = s.pending;
  if (buf === "") {
    return "";
  }
  const chars = _M0MPC16string6String9to__array(buf);
  const ends = new _M0TPB5ArrayGiE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  const line_start = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 10) {
        const line = _M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, line_start.val, i.val);
        if (_M0FP212yuxuan_2dfan8moonmark20is__blank__raw__line(line)) {
          _M0MPC15array5Array4pushGiE(ends, i.val + 1 | 0);
        }
        line_start.val = i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const e = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGiE(ends) - 1 | 0);
  while (true) {
    if (e.val >= 0) {
      const end_pos = _M0MPC15array5Array2atGiE(ends, e.val);
      const prefix = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, 0, end_pos));
      let html;
      _L: {
        _L$2: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark18stream__try__flush(s, prefix, end_pos);
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _html = _Some;
            html = _html;
            break _L$2;
          }
          break _L;
        }
        return html;
      }
      e.val = e.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return "";
}
function _M0FP212yuxuan_2dfan8moonmark12stream__feed(s, chunk) {
  s.pending = `${s.pending}${chunk}`;
  return _M0FP212yuxuan_2dfan8moonmark13stream__flush(s);
}
function _M0FP212yuxuan_2dfan8moonmark14stream__finish(s) {
  const rest = s.pending;
  s.pending = "";
  if (rest === "") {
    return "";
  }
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(rest, s.opts);
}
function _M0FP212yuxuan_2dfan8moonmark23with__definition__lists(opts) {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(opts.gfm, opts.tables, opts.strikethrough, opts.task_lists, opts.autolinks, opts.footnotes, opts.tagfilter, opts.highlight, true, opts.subscript, opts.superscript, opts.math);
}
function _M0FP212yuxuan_2dfan8moonmark15with__highlight(opts) {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(opts.gfm, opts.tables, opts.strikethrough, opts.task_lists, opts.autolinks, opts.footnotes, opts.tagfilter, true, opts.definition_lists, opts.subscript, opts.superscript, opts.math);
}
function _M0FP212yuxuan_2dfan8moonmark15with__subscript(opts) {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(opts.gfm, opts.tables, opts.strikethrough, opts.task_lists, opts.autolinks, opts.footnotes, opts.tagfilter, opts.highlight, opts.definition_lists, true, opts.superscript, opts.math);
}
function _M0FP212yuxuan_2dfan8moonmark17with__superscript(opts) {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(opts.gfm, opts.tables, opts.strikethrough, opts.task_lists, opts.autolinks, opts.footnotes, opts.tagfilter, opts.highlight, opts.definition_lists, opts.subscript, true, opts.math);
}
function _M0FP212yuxuan_2dfan8moonmark18doc__site__options(config) {
  const opts = new _M0TPB8MutLocalGRP212yuxuan_2dfan8moonmark7OptionsE(config.gfm ? _M0FP212yuxuan_2dfan8moonmark12gfm__options() : _M0FP212yuxuan_2dfan8moonmark19commonmark__options());
  if (config.definition_lists) {
    opts.val = _M0FP212yuxuan_2dfan8moonmark23with__definition__lists(opts.val);
  }
  if (config.subscript) {
    opts.val = _M0FP212yuxuan_2dfan8moonmark15with__subscript(opts.val);
  }
  if (config.superscript) {
    opts.val = _M0FP212yuxuan_2dfan8moonmark17with__superscript(opts.val);
  }
  if (config.highlight) {
    opts.val = _M0FP212yuxuan_2dfan8moonmark15with__highlight(opts.val);
  }
  return opts.val;
}
function _M0FP212yuxuan_2dfan8moonmark11find__colon(s) {
  const chars = _M0MPC16string6String9to__array(s);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (_M0MPC15array5Array2atGcE(chars, i.val) === 58) {
        return i.val;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark22extract__front__matter(input) {
  const _bind = [];
  const fm = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined);
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(input);
  if (_M0MPC15array5Array6lengthGUiiEE(lines) < 2) {
    return { _0: fm, _1: input };
  }
  if (_M0MPC15array5Array6lengthGcE(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0MPC15array5Array2atGUiiEE(lines, 0))) !== 3 || _M0IP016_24default__implPB2Eq10not__equalGsE(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0MPC15array5Array2atGUiiEE(lines, 0))), "---")) {
    return { _0: fm, _1: input };
  }
  const close = new _M0TPB8MutLocalGiE(-1);
  const k = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      if (_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0MPC15array5Array2atGUiiEE(lines, k.val))) === "---" || _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark11trim__chars(_M0MPC15array5Array2atGUiiEE(lines, k.val))) === "...") {
        close.val = k.val;
        break;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (close.val < 0) {
    return { _0: fm, _1: input };
  }
  const j = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (j.val < close.val) {
      const line = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0MPC15array5Array2atGUiiEE(lines, j.val));
      let pos;
      _L: {
        _L$2: {
          const _bind$2 = _M0FP212yuxuan_2dfan8moonmark11find__colon(line);
          if (_bind$2 === undefined) {
          } else {
            const _Some = _bind$2;
            const _pos = _Some;
            pos = _pos;
            break _L$2;
          }
          break _L;
        }
        const key = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(line, 0, pos), undefined));
        const value = new _M0TPB8MutLocalGsE(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(line, pos + 1 | 0, undefined), undefined)));
        if (value.val.length >= 2) {
          const vchars = _M0MPC16string6String9to__array(value.val);
          const first = _M0MPC15array5Array2atGcE(vchars, 0);
          const last = _M0MPC15array5Array2atGcE(vchars, _M0MPC15array5Array6lengthGcE(vchars) - 1 | 0);
          if (first === 34 && last === 34 || first === 39 && last === 39) {
            value.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(value.val, 1, value.val.length - 1 | 0));
          }
        }
        if (_M0IP016_24default__implPB2Eq10not__equalGsE(key, "")) {
          _M0MPB3Map3setGssE(fm, key, value.val);
        }
      }
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const rest = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const m = new _M0TPB8MutLocalGiE(close.val + 1 | 0);
  while (true) {
    if (m.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      if (m.val > (close.val + 1 | 0)) {
        _M0IPB13StringBuilderPB6Logger13write__string(rest, "\n");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(rest, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0MPC15array5Array2atGUiiEE(lines, m.val)));
      m.val = m.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC16string6String11has__suffix(input, new _M0TPC16string10StringView("\n", 0, 1))) {
    _M0IPB13StringBuilderPB6Logger13write__string(rest, "\n");
  }
  return { _0: fm, _1: _M0MPB13StringBuilder10to__string(rest) };
}
function _M0FP212yuxuan_2dfan8moonmark14first__heading(md) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(md);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      const line = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0MPC15array5Array2atGUiiEE(lines, i.val));
      if (_M0MPC16string6String11has__prefix(line, new _M0TPC16string10StringView("# ", 0, 2))) {
        return _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(line, 2, undefined), undefined));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16doc__page__title(page) {
  let fm;
  let body;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark22extract__front__matter(page.markdown);
    const _fm = _bind._0;
    const _body = _bind._1;
    fm = _fm;
    body = _body;
    break _L;
  }
  const _bind = _M0MPB3Map3getGssE(fm, "title");
  if (_bind === undefined) {
    const _bind$2 = _M0FP212yuxuan_2dfan8moonmark14first__heading(body);
    if (_bind$2 === undefined) {
      return page.slug;
    } else {
      const _Some = _bind$2;
      const _h = _Some;
      return _h;
    }
  } else {
    const _Some = _bind;
    const _t = _Some;
    return _t;
  }
}
function _M0FP212yuxuan_2dfan8moonmark16sort__doc__pages(pages) {
  const seen = new _M0TPB5ArrayGsE([], 0);
  const deduped = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7DocPageE([], 0);
  const _bind = pages.len;
  const _bind$2 = pages.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const page = _bind$2[_];
      if (!_M0MPC15array5Array8containsGsE(seen, page.slug)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(seen, page.slug);
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(deduped, page);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const sections = new _M0TPB5ArrayGsE([], 0);
  const _bind$3 = deduped.len;
  const _bind$4 = deduped.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const page = _bind$4[_];
      if (!_M0MPC15array5Array8containsGsE(sections, page.section)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(sections, page.section);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7DocPageE([], 0);
  const _bind$5 = sections.len;
  const _bind$6 = sections.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$5) {
      const section = _bind$6[_];
      const group = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7DocPageE([], 0);
      const _bind$7 = deduped.len;
      const _bind$8 = deduped.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$7) {
          const page = _bind$8[_$2];
          if (page.section === section) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(group, page);
          }
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const i = new _M0TPB8MutLocalGiE(1);
      while (true) {
        if (i.val < _M0MPC15array5Array6lengthGUiiEE(group)) {
          const cur = _M0MPC15array5Array2atGUiiEE(group, i.val);
          const j = new _M0TPB8MutLocalGiE(i.val - 1 | 0);
          while (true) {
            if (j.val >= 0 && (_M0MPC15array5Array2atGUiiEE(group, j.val).order > cur.order || _M0MPC15array5Array2atGUiiEE(group, j.val).order === cur.order && _M0IP016_24default__implPB7Compare2gtGsE(_M0MPC15array5Array2atGUiiEE(group, j.val).slug, cur.slug))) {
              _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(group, j.val + 1 | 0, _M0MPC15array5Array2atGUiiEE(group, j.val));
              j.val = j.val - 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(group, j.val + 1 | 0, cur);
          i.val = i.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$9 = group.len;
      const _bind$10 = group.buf;
      let _tmp$5 = 0;
      while (true) {
        const _$2 = _tmp$5;
        if (_$2 < _bind$9) {
          const page = _bind$10[_$2];
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, page);
          _tmp$5 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark13doc__sections(pages) {
  const sections = new _M0TPB5ArrayGsE([], 0);
  const _bind = pages.len;
  const _bind$2 = pages.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const page = _bind$2[_];
      if (!_M0MPC15array5Array8containsGsE(sections, page.section)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(sections, page.section);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return sections;
}
function _M0FP212yuxuan_2dfan8moonmark9doc__body(page) {
  const _bind = _M0FP212yuxuan_2dfan8moonmark22extract__front__matter(page.markdown);
  const _body = _bind._1;
  return _body;
}
function _M0FP212yuxuan_2dfan8moonmark20render__inline__text(nodes, refs, sb) {
  const _bind = nodes.len;
  const _bind$2 = nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const n = _bind$2[_];
      let chars;
      _L: {
        _L$2: {
          let chars$2;
          _L$3: {
            _L$4: {
              let label;
              _L$5: {
                _L$6: {
                  let inner;
                  _L$7: {
                    _L$8: {
                      let inner$2;
                      _L$9: {
                        _L$10: {
                          let inner$3;
                          _L$11: {
                            _L$12: {
                              let inner$4;
                              _L$13: {
                                _L$14: {
                                  let dest;
                                  let inner$5;
                                  _L$15: {
                                    _L$16: {
                                      let inner$6;
                                      _L$17: {
                                        _L$18: {
                                          let inner$7;
                                          _L$19: {
                                            _L$20: {
                                              let chars$3;
                                              _L$21: {
                                                _L$22: {
                                                  let chars$4;
                                                  _L$23: {
                                                    _L$24: {
                                                      switch (n.$tag) {
                                                        case 0: {
                                                          const _Text = n;
                                                          const _chars = _Text._0;
                                                          chars$4 = _chars;
                                                          break _L$24;
                                                        }
                                                        case 1: {
                                                          const _Code = n;
                                                          const _chars$2 = _Code._0;
                                                          chars$3 = _chars$2;
                                                          break _L$22;
                                                        }
                                                        case 2: {
                                                          const _Emph = n;
                                                          const _inner = _Emph._0;
                                                          inner$7 = _inner;
                                                          break _L$20;
                                                        }
                                                        case 3: {
                                                          const _Strong = n;
                                                          const _inner$2 = _Strong._0;
                                                          inner$6 = _inner$2;
                                                          break _L$18;
                                                        }
                                                        case 4: {
                                                          const _Link = n;
                                                          const _inner$3 = _Link._0;
                                                          const _dest = _Link._1;
                                                          dest = _dest;
                                                          inner$5 = _inner$3;
                                                          break _L$16;
                                                        }
                                                        case 5: {
                                                          const _Image = n;
                                                          const _inner$4 = _Image._0;
                                                          inner$4 = _inner$4;
                                                          break _L$14;
                                                        }
                                                        case 6: {
                                                          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
                                                          break;
                                                        }
                                                        case 7: {
                                                          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
                                                          break;
                                                        }
                                                        case 8: {
                                                          break;
                                                        }
                                                        case 9: {
                                                          break;
                                                        }
                                                        case 10: {
                                                          const _Strikethrough = n;
                                                          const _inner$5 = _Strikethrough._0;
                                                          inner$3 = _inner$5;
                                                          break _L$12;
                                                        }
                                                        case 12: {
                                                          const _Subscript = n;
                                                          const _inner$6 = _Subscript._0;
                                                          inner$2 = _inner$6;
                                                          break _L$10;
                                                        }
                                                        case 13: {
                                                          const _Superscript = n;
                                                          const _inner$7 = _Superscript._0;
                                                          inner = _inner$7;
                                                          break _L$8;
                                                        }
                                                        case 11: {
                                                          const _FootnoteRef = n;
                                                          const _label = _FootnoteRef._0;
                                                          label = _label;
                                                          break _L$6;
                                                        }
                                                        case 14: {
                                                          const _MathInline = n;
                                                          const _chars$3 = _MathInline._0;
                                                          chars$2 = _chars$3;
                                                          break _L$4;
                                                        }
                                                        default: {
                                                          const _MathDisplay = n;
                                                          const _chars$4 = _MathDisplay._0;
                                                          chars = _chars$4;
                                                          break _L$2;
                                                        }
                                                      }
                                                      break _L$23;
                                                    }
                                                    _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars$4));
                                                  }
                                                  break _L$21;
                                                }
                                                _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars$3));
                                              }
                                              break _L$19;
                                            }
                                            _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$7, refs, sb);
                                          }
                                          break _L$17;
                                        }
                                        _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$6, refs, sb);
                                      }
                                      break _L$15;
                                    }
                                    const text_sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                                    _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$5, refs, text_sb);
                                    const text = _M0MPB13StringBuilder10to__string(text_sb);
                                    _M0IPB13StringBuilderPB6Logger13write__string(sb, text);
                                    if (_M0IP016_24default__implPB2Eq10not__equalGsE(dest, "") && _M0IP016_24default__implPB2Eq10not__equalGsE(dest, text)) {
                                      _M0IPB13StringBuilderPB6Logger13write__string(sb, ` (${dest})`);
                                    }
                                  }
                                  break _L$13;
                                }
                                _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$4, refs, sb);
                              }
                              break _L$11;
                            }
                            _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$3, refs, sb);
                          }
                          break _L$9;
                        }
                        _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner$2, refs, sb);
                      }
                      break _L$7;
                    }
                    _M0FP212yuxuan_2dfan8moonmark20render__inline__text(inner, refs, sb);
                  }
                  break _L$5;
                }
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `[${label}]`);
              }
              break _L$3;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars$2));
          }
          break _L;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(chars));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark23write__text__table__row(cells, refs, opts, sb) {
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = cells.len;
  const _bind$2 = cells.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const cell = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, " | ");
      }
      first.val = false;
      _M0FP212yuxuan_2dfan8moonmark20render__inline__text(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(cell, refs, opts, new _M0TPB5ArrayGsE([], 0)), refs, sb);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
}
function _M0FP212yuxuan_2dfan8moonmark20render__blocks__text(blocks, refs, opts, sb) {
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      _M0FP212yuxuan_2dfan8moonmark19render__block__text(b, refs, opts, sb);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark19render__block__text(b, refs, opts, sb) {
  let terms;
  let definitions;
  _L: {
    let headers;
    let rows;
    _L$2: {
      let items;
      let ordered;
      let start;
      _L$3: {
        let inner;
        _L$4: {
          let content;
          _L$5: {
            let content$2;
            _L$6: {
              let text;
              _L$7: {
                let text$2;
                _L$8: {
                  switch (b.$tag) {
                    case 0: {
                      const _Heading = b;
                      const _text = _Heading._1;
                      text$2 = _text;
                      break _L$8;
                    }
                    case 1: {
                      const _Paragraph = b;
                      const _text$2 = _Paragraph._0;
                      text = _text$2;
                      break _L$7;
                    }
                    case 2: {
                      const _CodeBlock = b;
                      const _content = _CodeBlock._0;
                      content$2 = _content;
                      break _L$6;
                    }
                    case 3: {
                      return;
                    }
                    case 9: {
                      const _MathBlock = b;
                      const _content$2 = _MathBlock._0;
                      content = _content$2;
                      break _L$5;
                    }
                    case 4: {
                      _M0IPB13StringBuilderPB6Logger13write__string(sb, "---\n\n");
                      return;
                    }
                    case 5: {
                      const _BlockQuote = b;
                      const _inner = _BlockQuote._0;
                      inner = _inner;
                      break _L$4;
                    }
                    case 6: {
                      const _List = b;
                      const _ordered = _List._0;
                      const _start = _List._1;
                      const _items = _List._2;
                      items = _items;
                      ordered = _ordered;
                      start = _start;
                      break _L$3;
                    }
                    case 7: {
                      const _Table = b;
                      const _headers = _Table._0;
                      const _rows = _Table._2;
                      headers = _headers;
                      rows = _rows;
                      break _L$2;
                    }
                    default: {
                      const _DefinitionList = b;
                      const _terms = _DefinitionList._0;
                      const _definitions = _DefinitionList._1;
                      terms = _terms;
                      definitions = _definitions;
                      break _L;
                    }
                  }
                }
                _M0FP212yuxuan_2dfan8moonmark20render__inline__text(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text$2, refs, opts, new _M0TPB5ArrayGsE([], 0)), refs, sb);
                _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n\n");
                return;
              }
              _M0FP212yuxuan_2dfan8moonmark20render__inline__text(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text, refs, opts, new _M0TPB5ArrayGsE([], 0)), refs, sb);
              _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n\n");
              return;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(content$2));
            if (!_M0MPC16string6String11has__suffix(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(content$2), new _M0TPC16string10StringView("\n", 0, 1))) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
            return;
          }
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `${_M0FP212yuxuan_2dfan8moonmark17chars__to__string(content)}\n\n`);
          return;
        }
        const inner_sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        _M0FP212yuxuan_2dfan8moonmark20render__blocks__text(inner, refs, opts, inner_sb);
        const _it = _M0MPC16string6String5split(_M0MPB13StringBuilder10to__string(inner_sb), new _M0TPC16string10StringView("\n", 0, 1));
        while (true) {
          let line;
          _L$5: {
            const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
            if (_bind === undefined) {
              break;
            } else {
              const _Some = _bind;
              const _line = _Some;
              line = _line;
              break _L$5;
            }
          }
          if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(line, new _M0TPC16string10StringView("", 0, 0))) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `> ${_M0MPC16string10StringView9to__owned(line)}\n`);
          }
          continue;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
        return;
      }
      const n = new _M0TPB8MutLocalGiE(start);
      const _bind = items.len;
      const _bind$2 = items.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind) {
          const item = _bind$2[_];
          const prefix = ordered ? `${_M0MPC13int3Int18to__string_2einner(n.val, 10)}. ` : "- ";
          n.val = n.val + 1 | 0;
          const item_sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const first = new _M0TPB8MutLocalGbE(true);
          const _bind$3 = item.len;
          const _bind$4 = item.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$3) {
              const ib = _bind$4[_$2];
              if (!first.val) {
                _M0IPB13StringBuilderPB6Logger13write__string(item_sb, "\n");
              }
              first.val = false;
              _M0FP212yuxuan_2dfan8moonmark19render__block__text(ib, refs, opts, item_sb);
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const text = _M0MPC16string10StringView9to__owned(_M0MPC16string6String9trim__end(_M0MPB13StringBuilder10to__string(item_sb), undefined));
          const lines = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
          const li = new _M0TPB8MutLocalGiE(0);
          const _it = lines;
          while (true) {
            let line;
            _L$4: {
              const _bind$5 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
              if (_bind$5 === undefined) {
                break;
              } else {
                const _Some = _bind$5;
                const _line = _Some;
                line = _line;
                break _L$4;
              }
            }
            if (li.val === 0) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `${prefix}${_M0MPC16string10StringView9to__owned(line)}\n`);
            } else {
              if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(line, new _M0TPC16string10StringView("", 0, 0))) {
                _M0IPB13StringBuilderPB6Logger13write__string(sb, `  ${_M0MPC16string10StringView9to__owned(line)}\n`);
              }
            }
            li.val = li.val + 1 | 0;
            continue;
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      return;
    }
    _M0FP212yuxuan_2dfan8moonmark23write__text__table__row(headers, refs, opts, sb);
    const _bind = rows.len;
    const _bind$2 = rows.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const row = _bind$2[_];
        _M0FP212yuxuan_2dfan8moonmark23write__text__table__row(row, refs, opts, sb);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
    return;
  }
  const _bind = terms.len;
  const _bind$2 = terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const term = _bind$2[_];
      _M0FP212yuxuan_2dfan8moonmark20render__inline__text(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(term, refs, opts, new _M0TPB5ArrayGsE([], 0)), refs, sb);
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = definitions.len;
  const _bind$4 = definitions.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const definition = _bind$4[_];
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "  ");
      _M0FP212yuxuan_2dfan8moonmark20render__inline__text(_M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(definition, refs, opts, new _M0TPB5ArrayGsE([], 0)), refs, sb);
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
}
function _M0FP212yuxuan_2dfan8moonmark30to__plain__text__with__options(input, opts) {
  let cleaned;
  _L: {
    let _bind;
    if (opts.footnotes) {
      _bind = _M0FP212yuxuan_2dfan8moonmark18extract__footnotes(input);
    } else {
      const _bind$2 = [];
      _bind = { _0: input, _1: _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$2, 0, 0), undefined) };
    }
    const _cleaned = _bind._0;
    cleaned = _cleaned;
    break _L;
  }
  let blocks;
  let refs;
  _L$2: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(cleaned, opts);
    const _blocks = _bind._0;
    const _refs = _bind._1;
    blocks = _blocks;
    refs = _refs;
    break _L$2;
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0FP212yuxuan_2dfan8moonmark20render__blocks__text(blocks, refs, opts, sb);
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark12doc__excerpt(page, opts, max_chars) {
  const plain = _M0FP212yuxuan_2dfan8moonmark30to__plain__text__with__options(_M0FP212yuxuan_2dfan8moonmark9doc__body(page), opts);
  const chars = _M0MPC16string6String9to__array(plain);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const prev_space = new _M0TPB8MutLocalGbE(true);
  const n = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && n.val < max_chars) {
      const c = _M0MPC15array5Array2atGcE(chars, i.val) === 10 ? 32 : _M0MPC15array5Array2atGcE(chars, i.val);
      if (c === 32 || c === 9) {
        if (!prev_space.val) {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 32);
          n.val = n.val + 1 | 0;
        }
        prev_space.val = true;
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
        n.val = n.val + 1 | 0;
        prev_space.val = false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = _M0MPC16string10StringView9to__owned(_M0MPC16string6String9trim__end(_M0MPB13StringBuilder10to__string(sb), undefined));
  return i.val < _M0MPC15array5Array6lengthGcE(chars) ? `${out}…` : out;
}
function _M0FP212yuxuan_2dfan8moonmark17add__heading__ids(html, entries) {
  if (_M0MPC15array5Array6lengthGUiiEE(entries) === 0) {
    return html;
  }
  const chars = _M0MPC16string6String9to__array(html);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const e = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars)) {
      if (e.val < _M0MPC15array5Array6lengthGUiiEE(entries) && ((i.val + 3 | 0) < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, i.val) === 60 && (_M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 104 && (_M0MPC15array5Array2atGcE(chars, i.val + 2 | 0) >= 49 && (_M0MPC15array5Array2atGcE(chars, i.val + 2 | 0) <= 54 && (_M0MPC15array5Array2atGcE(chars, i.val + 3 | 0) === 62 && (_M0MPC15array5Array2atGcE(chars, i.val + 2 | 0) - 48 | 0) === _M0MPC15array5Array2atGUiiEE(entries, e.val).level))))))) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, `<h${_M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array2atGUiiEE(entries, e.val).level, 10)} id=\"${_M0MPC15array5Array2atGUiiEE(entries, e.val).anchor}\">`);
        e.val = e.val + 1 | 0;
        i.val = i.val + 4 | 0;
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(chars, i.val));
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark14doc__site__css() {
  return "body{font-family:system-ui,sans-serif;margin:0;line-height:1.6;color:#1a1a1a}.layout{display:flex;min-height:100vh}nav.sidebar{width:240px;flex-shrink:0;background:#f6f6f6;padding:20px 16px;border-right:1px solid #ddd}nav.sidebar h2{font-size:13px;text-transform:uppercase;letter-spacing:.05em;color:#666;margin:20px 0 6px}nav.sidebar h2:first-child{margin-top:0}nav.sidebar ul{list-style:none;margin:0;padding:0}nav.sidebar a{display:block;padding:4px 8px;border-radius:6px;color:#1a1a1a;text-decoration:none}nav.sidebar a.active{background:#222;color:#fff}main{flex:1;max-width:760px;padding:24px 32px}main a{color:#0b5fff}.prevnext{display:flex;justify-content:space-between;margin-top:32px;border-top:1px solid #ddd;padding-top:16px}pre{background:#8882;padding:12px;border-radius:8px;overflow-x:auto}code{background:#8882;padding:1px 5px;border-radius:4px}pre code{background:none;padding:0}blockquote{border-left:3px solid #888;margin-left:0;padding-left:12px;color:#666}img{max-width:100%}table{border-collapse:collapse}th,td{border:1px solid #888;padding:6px 12px}@media (max-width:700px){.layout{flex-direction:column}nav.sidebar{width:auto;border-right:none;border-bottom:1px solid #ddd}main{padding:16px}}";
}
function _M0FP212yuxuan_2dfan8moonmark14doc__site__nav(pages, current) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "<nav class=\"sidebar\">\n");
  const _bind = _M0FP212yuxuan_2dfan8moonmark13doc__sections(pages);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const section = _bind$3[_];
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `<h2>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(section)}</h2>\n<ul>\n`);
      const _bind$4 = pages.len;
      const _bind$5 = pages.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const page = _bind$5[_$2];
          if (page.section === section) {
            const cls = page.slug === current ? " class=\"active\"" : "";
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li><a href=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(page.slug)}.html\"${cls}>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0FP212yuxuan_2dfan8moonmark16doc__page__title(page))}</a></li>\n`);
          }
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "</ul>\n");
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "</nav>\n");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark15doc__prev__next(pages, page) {
  const idx = new _M0TPB8MutLocalGiE(-1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(pages)) {
      if (_M0MPC15array5Array2atGUiiEE(pages, i.val).slug === page.slug) {
        idx.val = i.val;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (idx.val < 0) {
    return "";
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "<div class=\"prevnext\">\n");
  if (idx.val > 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, `<a href=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0MPC15array5Array2atGUiiEE(pages, idx.val - 1 | 0).slug)}.html\">← ${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0FP212yuxuan_2dfan8moonmark16doc__page__title(_M0MPC15array5Array2atGUiiEE(pages, idx.val - 1 | 0)))}</a>\n`);
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "<span></span>\n");
  }
  if ((idx.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(pages)) {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, `<a href=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0MPC15array5Array2atGUiiEE(pages, idx.val + 1 | 0).slug)}.html\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0FP212yuxuan_2dfan8moonmark16doc__page__title(_M0MPC15array5Array2atGUiiEE(pages, idx.val + 1 | 0)))} →</a>\n`);
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "</div>\n");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark22doc__site__page__shell(config, pages, current, title, body) {
  return `<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n<meta charset=\"utf-8\">\n<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n<title>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(title)} — ${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(config.title)}</title>\n<style>${_M0FP212yuxuan_2dfan8moonmark14doc__site__css()}</style>\n</head>\n<body>\n<div class=\"layout\">\n${_M0FP212yuxuan_2dfan8moonmark14doc__site__nav(pages, current)}<main>\n${body}</main>\n</div>\n</body>\n</html>\n`;
}
function _M0FP212yuxuan_2dfan8moonmark24doc__search__index__json(pages, config) {
  const opts = _M0FP212yuxuan_2dfan8moonmark18doc__site__options(config);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "[");
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = pages.len;
  const _bind$2 = pages.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const page = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, ",");
      }
      first.val = false;
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `{\"slug\":\"${_M0FP212yuxuan_2dfan8moonmark12json__escape(page.slug)}\",\"title\":\"${_M0FP212yuxuan_2dfan8moonmark12json__escape(_M0FP212yuxuan_2dfan8moonmark16doc__page__title(page))}\",\"headings\":[`);
      const hfirst = new _M0TPB8MutLocalGbE(true);
      const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19table__of__contents(_M0FP212yuxuan_2dfan8moonmark9doc__body(page));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const entry = _bind$5[_$2];
          if (!hfirst.val) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, ",");
          }
          hfirst.val = false;
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `\"${_M0FP212yuxuan_2dfan8moonmark12json__escape(entry.text)}\"`);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `],\"text\":\"${_M0FP212yuxuan_2dfan8moonmark12json__escape(_M0FP212yuxuan_2dfan8moonmark12doc__excerpt(page, opts, 200))}\"}`);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "]");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark17doc__search__page(config, pages) {
  const index = _M0FP212yuxuan_2dfan8moonmark24doc__search__index__json(pages, config);
  const body = `<h1>搜索</h1>\n<p><input id=\"q\" type=\"search\" placeholder=\"输入关键词搜索文档…\" style=\"width:100%;padding:10px;font-size:16px\" autofocus></p>\n<ul id=\"results\"></ul>\n<script>\nvar INDEX = ${index};\nvar q = document.getElementById('q');\nvar out = document.getElementById('results');\nfunction render() {\n  var needle = q.value.trim().toLowerCase();\n  var html = '';\n  INDEX.forEach(function (page) {\n    var hay = (page.title + ' ' + page.headings.join(' ') + ' ' + page.text).toLowerCase();\n    if (!needle || hay.indexOf(needle) >= 0) {\n      html += '<li><a href=\"' + page.slug + '.html\">' + page.title + '</a> — ' + page.text + '</li>';\n    }\n  });\n  out.innerHTML = html || '<li>没有找到匹配的页面。</li>';\n}\nq.addEventListener('input', render);\nrender();\n</script>\n`;
  return _M0FP212yuxuan_2dfan8moonmark22doc__site__page__shell(config, pages, "", `${config.title} · 搜索`, body);
}
function _M0FP212yuxuan_2dfan8moonmark12doc__sitemap(pages, config) {
  const base_chars = _M0MPC16string6String9to__array(config.base_url);
  const base = _M0MPC15array5Array6lengthGcE(base_chars) > 0 && _M0MPC15array5Array2atGcE(base_chars, _M0MPC15array5Array6lengthGcE(base_chars) - 1 | 0) === 47 ? _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(base_chars, 0, _M0MPC15array5Array6lengthGcE(base_chars) - 1 | 0)) : config.base_url;
  const prefix = base === "" ? "" : `${base}/`;
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n<url><loc>${prefix}index.html</loc></url>\n`);
  const _bind = pages.len;
  const _bind$2 = pages.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const page = _bind$2[_];
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `<url><loc>${prefix}${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(page.slug)}.html</loc></url>\n`);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "</urlset>\n");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark21collect__blocks__text(blocks, refs, opts, sb) {
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      let terms;
      let definitions;
      _L: {
        _L$2: {
          let header;
          let rows;
          _L$3: {
            _L$4: {
              let items;
              _L$5: {
                _L$6: {
                  let inner;
                  _L$7: {
                    _L$8: {
                      let text;
                      _L$9: {
                        _L$10: {
                          let text$2;
                          _L$11: {
                            _L$12: {
                              let text$3;
                              _L$13: {
                                _L$14: {
                                  switch (b.$tag) {
                                    case 0: {
                                      const _Heading = b;
                                      const _text = _Heading._1;
                                      text$3 = _text;
                                      break _L$14;
                                    }
                                    case 1: {
                                      const _Paragraph = b;
                                      const _text$2 = _Paragraph._0;
                                      text$2 = _text$2;
                                      break _L$12;
                                    }
                                    case 2: {
                                      const _CodeBlock = b;
                                      const _text$3 = _CodeBlock._0;
                                      text = _text$3;
                                      break _L$10;
                                    }
                                    case 5: {
                                      const _BlockQuote = b;
                                      const _inner = _BlockQuote._0;
                                      inner = _inner;
                                      break _L$8;
                                    }
                                    case 6: {
                                      const _List = b;
                                      const _items = _List._2;
                                      items = _items;
                                      break _L$6;
                                    }
                                    case 7: {
                                      const _Table = b;
                                      const _header = _Table._0;
                                      const _rows = _Table._2;
                                      header = _header;
                                      rows = _rows;
                                      break _L$4;
                                    }
                                    case 8: {
                                      const _DefinitionList = b;
                                      const _terms = _DefinitionList._0;
                                      const _definitions = _DefinitionList._1;
                                      terms = _terms;
                                      definitions = _definitions;
                                      break _L$2;
                                    }
                                  }
                                  break _L$13;
                                }
                                const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text$3, refs, opts, new _M0TPB5ArrayGsE([], 0));
                                _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
                                _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
                              }
                              break _L$11;
                            }
                            const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(text$2, refs, opts, new _M0TPB5ArrayGsE([], 0));
                            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
                            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
                          }
                          break _L$9;
                        }
                        _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(text));
                        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
                      }
                      break _L$7;
                    }
                    _M0FP212yuxuan_2dfan8moonmark21collect__blocks__text(inner, refs, opts, sb);
                  }
                  break _L$5;
                }
                const _bind$3 = items.len;
                const _bind$4 = items.buf;
                let _tmp$2 = 0;
                while (true) {
                  const _$2 = _tmp$2;
                  if (_$2 < _bind$3) {
                    const item = _bind$4[_$2];
                    _M0FP212yuxuan_2dfan8moonmark21collect__blocks__text(item, refs, opts, sb);
                    _tmp$2 = _$2 + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
              }
              break _L$3;
            }
            const _bind$3 = header.len;
            const _bind$4 = header.buf;
            let _tmp$2 = 0;
            while (true) {
              const _$2 = _tmp$2;
              if (_$2 < _bind$3) {
                const cell = _bind$4[_$2];
                const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(cell, refs, opts, new _M0TPB5ArrayGsE([], 0));
                _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
                _M0IPB13StringBuilderPB6Logger13write__string(sb, " ");
                _tmp$2 = _$2 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            const _bind$5 = rows.len;
            const _bind$6 = rows.buf;
            let _tmp$3 = 0;
            while (true) {
              const _$2 = _tmp$3;
              if (_$2 < _bind$5) {
                const row = _bind$6[_$2];
                const _bind$7 = row.len;
                const _bind$8 = row.buf;
                let _tmp$4 = 0;
                while (true) {
                  const _$3 = _tmp$4;
                  if (_$3 < _bind$7) {
                    const cell = _bind$8[_$3];
                    const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(cell, refs, opts, new _M0TPB5ArrayGsE([], 0));
                    _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
                    _M0IPB13StringBuilderPB6Logger13write__string(sb, " ");
                    _tmp$4 = _$3 + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
                _tmp$3 = _$2 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
          }
          break _L;
        }
        const _bind$3 = terms.len;
        const _bind$4 = terms.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$3) {
            const term = _bind$4[_$2];
            const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(term, refs, opts, new _M0TPB5ArrayGsE([], 0));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$5 = definitions.len;
        const _bind$6 = definitions.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$5) {
            const definition = _bind$6[_$2];
            const nodes = _M0FP212yuxuan_2dfan8moonmark28parse__inline__with__options(definition, refs, opts, new _M0TPB5ArrayGsE([], 0));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19inline__plain__text(nodes));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark23collect__document__text(blocks, refs, opts) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0FP212yuxuan_2dfan8moonmark21collect__blocks__text(blocks, refs, opts, sb);
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark17count__paragraphs(blocks) {
  const n = new _M0TPB8MutLocalGiE(0);
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      let items;
      _L: {
        _L$2: {
          let inner;
          _L$3: {
            _L$4: {
              switch (b.$tag) {
                case 1: {
                  n.val = n.val + 1 | 0;
                  break;
                }
                case 5: {
                  const _BlockQuote = b;
                  const _inner = _BlockQuote._0;
                  inner = _inner;
                  break _L$4;
                }
                case 6: {
                  const _List = b;
                  const _items = _List._2;
                  items = _items;
                  break _L$2;
                }
              }
              break _L$3;
            }
            n.val = n.val + _M0FP212yuxuan_2dfan8moonmark17count__paragraphs(inner) | 0;
          }
          break _L;
        }
        const _bind$3 = items.len;
        const _bind$4 = items.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$3) {
            const item = _bind$4[_$2];
            n.val = n.val + _M0FP212yuxuan_2dfan8moonmark17count__paragraphs(item) | 0;
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP212yuxuan_2dfan8moonmark13is__cjk__char(c) {
  const cp = c;
  return cp >= 13312 && cp <= 19903 || (cp >= 19968 && cp <= 40959 || (cp >= 63744 && cp <= 64255 || (cp >= 12352 && cp <= 12543 || cp >= 44032 && cp <= 55215)));
}
function _M0FP212yuxuan_2dfan8moonmark19count__words__chars(text) {
  const words = new _M0TPB8MutLocalGiE(0);
  const chars = new _M0TPB8MutLocalGiE(0);
  const in_word = new _M0TPB8MutLocalGbE(false);
  const _bind = _M0MPC16string6String9to__array(text);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      if (_M0FP212yuxuan_2dfan8moonmark15is__unicode__ws(c)) {
        in_word.val = false;
      } else {
        if (_M0FP212yuxuan_2dfan8moonmark13is__cjk__char(c)) {
          words.val = words.val + 1 | 0;
          chars.val = chars.val + 1 | 0;
          in_word.val = false;
        } else {
          chars.val = chars.val + 1 | 0;
          if (!in_word.val) {
            words.val = words.val + 1 | 0;
            in_word.val = true;
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: words.val, _1: chars.val };
}
function _M0FP212yuxuan_2dfan8moonmark15heading__issues(toc, h1) {
  const issues = new _M0TPB5ArrayGsE([], 0);
  if (h1 > 1) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, `多个一级标题（${_M0MPC13int3Int18to__string_2einner(h1, 10)} 个），建议只保留一个`);
  }
  if (_M0MPC15array5Array6lengthGUiiEE(toc) > 0) {
    if (_M0MPC15array5Array2atGUiiEE(toc, 0).level !== 1) {
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, "第一个标题不是一级标题");
    }
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(toc)) {
        if (_M0MPC15array5Array2atGUiiEE(toc, i.val).text === "") {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, "存在空标题");
          break;
        }
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const j = new _M0TPB8MutLocalGiE(1);
    while (true) {
      if (j.val < _M0MPC15array5Array6lengthGUiiEE(toc)) {
        const prev = _M0MPC15array5Array2atGUiiEE(toc, j.val - 1 | 0).level;
        const cur = _M0MPC15array5Array2atGUiiEE(toc, j.val).level;
        if (cur > (prev + 1 | 0)) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, `标题跳级：第 ${_M0MPC13int3Int18to__string_2einner(prev, 10)} 级后直接出现第 ${_M0MPC13int3Int18to__string_2einner(cur, 10)} 级`);
        }
        j.val = j.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return issues;
}
function _M0FP212yuxuan_2dfan8moonmark22heading__level__counts(toc) {
  const h1 = new _M0TPB8MutLocalGiE(0);
  const h2 = new _M0TPB8MutLocalGiE(0);
  const h3 = new _M0TPB8MutLocalGiE(0);
  const h4 = new _M0TPB8MutLocalGiE(0);
  const h5 = new _M0TPB8MutLocalGiE(0);
  const h6 = new _M0TPB8MutLocalGiE(0);
  const _bind = toc.len;
  const _bind$2 = toc.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = _bind$2[_];
      const _bind$3 = e.level;
      switch (_bind$3) {
        case 1: {
          h1.val = h1.val + 1 | 0;
          break;
        }
        case 2: {
          h2.val = h2.val + 1 | 0;
          break;
        }
        case 3: {
          h3.val = h3.val + 1 | 0;
          break;
        }
        case 4: {
          h4.val = h4.val + 1 | 0;
          break;
        }
        case 5: {
          h5.val = h5.val + 1 | 0;
          break;
        }
        default: {
          h6.val = h6.val + 1 | 0;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: h1.val, _1: h2.val, _2: h3.val, _3: h4.val, _4: h5.val, _5: h6.val };
}
function _M0FP212yuxuan_2dfan8moonmark32analyze__document__with__options(input, opts) {
  let blocks;
  let refs;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(input, opts);
    const _blocks = _bind._0;
    const _refs = _bind._1;
    blocks = _blocks;
    refs = _refs;
    break _L;
  }
  const plain = _M0FP212yuxuan_2dfan8moonmark23collect__document__text(blocks, refs, opts);
  let words;
  let chars;
  _L$2: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark19count__words__chars(plain);
    const _words = _bind._0;
    const _chars = _bind._1;
    words = _words;
    chars = _chars;
    break _L$2;
  }
  let stats;
  _L$3: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark33render__with__options__and__stats(input, opts);
    const _stats = _bind._1;
    stats = _stats;
    break _L$3;
  }
  const toc = _M0FP212yuxuan_2dfan8moonmark19table__of__contents(input);
  let h5;
  let h3;
  let h1;
  let h2;
  let h4;
  let h6;
  _L$4: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark22heading__level__counts(toc);
    const _h1 = _bind._0;
    const _h2 = _bind._1;
    const _h3 = _bind._2;
    const _h4 = _bind._3;
    const _h5 = _bind._4;
    const _h6 = _bind._5;
    h5 = _h5;
    h3 = _h3;
    h1 = _h1;
    h2 = _h2;
    h4 = _h4;
    h6 = _h6;
    break _L$4;
  }
  const issues = _M0FP212yuxuan_2dfan8moonmark15heading__issues(toc, h1);
  let _tmp;
  if (words === 0) {
    _tmp = 0;
  } else {
    if (200 === 0) {
      $panic();
    }
    _tmp = (words + 199 | 0) / 200 | 0;
  }
  return new _M0TP212yuxuan_2dfan8moonmark11DocAnalysis(words, chars, _tmp, _M0MPC15array5Array6lengthGUiiEE(toc), h1, h2, h3, h4, h5, h6, _M0FP212yuxuan_2dfan8moonmark17count__paragraphs(blocks), stats.links, stats.images, stats.code_blocks, stats.tables, stats.list_items, stats.blocks, issues);
}
function _M0FP212yuxuan_2dfan8moonmark19generate__doc__site(pages, config) {
  const pages$2 = _M0FP212yuxuan_2dfan8moonmark16sort__doc__pages(pages);
  const opts = _M0FP212yuxuan_2dfan8moonmark18doc__site__options(config);
  const out = new _M0TPB5ArrayGUssEE([], 0);
  const home = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(home, `<h1>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(config.title)}</h1>\n`);
  if (_M0MPC15array5Array6lengthGUiiEE(pages$2) === 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(home, "<p>暂无页面。</p>\n");
  }
  const _bind = _M0FP212yuxuan_2dfan8moonmark13doc__sections(pages$2);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const section = _bind$3[_];
      _M0IPB13StringBuilderPB6Logger13write__string(home, `<h2>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(section)}</h2>\n<ul>\n`);
      const _bind$4 = pages$2.len;
      const _bind$5 = pages$2.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const page = _bind$5[_$2];
          if (page.section === section) {
            const mins = _M0FP212yuxuan_2dfan8moonmark32analyze__document__with__options(_M0FP212yuxuan_2dfan8moonmark9doc__body(page), opts).reading_minutes;
            _M0IPB13StringBuilderPB6Logger13write__string(home, `<li><a href=\"${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(page.slug)}.html\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0FP212yuxuan_2dfan8moonmark16doc__page__title(page))}</a> — 约 ${_M0MPC13int3Int18to__string_2einner(mins, 10)} 分钟 · ${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(_M0FP212yuxuan_2dfan8moonmark12doc__excerpt(page, opts, 120))}</li>\n`);
          }
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger13write__string(home, "</ul>\n");
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(home, "<p><a href=\"search.html\">搜索文档 →</a></p>\n");
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, { _0: "index.html", _1: _M0FP212yuxuan_2dfan8moonmark22doc__site__page__shell(config, pages$2, "", config.title, _M0MPB13StringBuilder10to__string(home)) });
  const _bind$4 = pages$2.len;
  const _bind$5 = pages$2.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const page = _bind$5[_];
      let fm;
      let body_md;
      _L: {
        const _bind$6 = _M0FP212yuxuan_2dfan8moonmark22extract__front__matter(page.markdown);
        const _fm = _bind$6._0;
        const _body_md = _bind$6._1;
        fm = _fm;
        body_md = _body_md;
        break _L;
      }
      const entries = _M0FP212yuxuan_2dfan8moonmark19table__of__contents(body_md);
      const body_html = _M0FP212yuxuan_2dfan8moonmark17add__heading__ids(_M0FP212yuxuan_2dfan8moonmark21render__with__options(body_md, opts), entries);
      const toc_html = _M0MPC15array5Array6lengthGUiiEE(entries) === 0 ? "" : `<aside>\n<h2>本页目录</h2>\n${_M0FP212yuxuan_2dfan8moonmark11render__toc(entries)}</aside>\n`;
      const body = `${toc_html}${body_html}${_M0FP212yuxuan_2dfan8moonmark15doc__prev__next(pages$2, page)}`;
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, { _0: `${page.slug}.html`, _1: _M0FP212yuxuan_2dfan8moonmark22doc__site__page__shell(config, pages$2, page.slug, _M0FP212yuxuan_2dfan8moonmark16doc__page__title(page), body) });
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, { _0: "search.html", _1: _M0FP212yuxuan_2dfan8moonmark17doc__search__page(config, pages$2) });
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, { _0: "search-index.json", _1: _M0FP212yuxuan_2dfan8moonmark24doc__search__index__json(pages$2, config) });
  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, { _0: "sitemap.xml", _1: _M0FP212yuxuan_2dfan8moonmark12doc__sitemap(pages$2, config) });
  return out;
}
function _M0FP212yuxuan_2dfan8moonmark6render(input) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(input, _M0FP212yuxuan_2dfan8moonmark19commonmark__options());
}
function _M0FP212yuxuan_2dfan8moonmark11render__gfm(input) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(input, _M0FP212yuxuan_2dfan8moonmark12gfm__options());
}
function _M0FP212yuxuan_2dfan8moonmark17bench__render__ms(input, opts, count) {
  const start = _M0FPC15bench23monotonic__clock__start();
  const keeper = _M0MPC15bench5Bench5Bench();
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < count) {
      const html = _M0FP212yuxuan_2dfan8moonmark21render__with__options(input, opts);
      _M0MPC15bench5Bench4keepGsE(keeper, html);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPC15bench21monotonic__clock__end(start) / 1000;
}
function _M0FP212yuxuan_2dfan8moonmark7version() {
  return "0.14.0";
}
function _M0FP212yuxuan_2dfan8moonmark13spec__version() {
  return "0.31.2";
}
function _M0FP212yuxuan_2dfan8moonmark31render__document__with__options(blocks, refs, opts, footnote_defs) {
  const _bind = _M0FP212yuxuan_2dfan8moonmark38render__document__stats__with__options(blocks, refs, opts, footnote_defs);
  const _html = _bind._0;
  return _html;
}
function _M0FP212yuxuan_2dfan8moonmark16render__document(blocks, refs) {
  const _tmp = _M0FP212yuxuan_2dfan8moonmark19commonmark__options();
  const _bind = [];
  return _M0FP212yuxuan_2dfan8moonmark31render__document__with__options(blocks, refs, _tmp, _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined));
}
function _M0FP212yuxuan_2dfan8moonmark19atx__heading__level(line) {
  const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
  if (indent > 3 || indent >= _M0MPC15array5Array6lengthGcE(line)) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(indent);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, k.val) === 35) {
      n.val = n.val + 1 | 0;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n.val === 0 || n.val > 6) {
    return undefined;
  }
  if (k.val >= _M0MPC15array5Array6lengthGcE(line)) {
    return n.val;
  }
  if (_M0MPC15array5Array2atGcE(line, k.val) === 32 || _M0MPC15array5Array2atGcE(line, k.val) === 9) {
    return n.val;
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16find__label__end(line, open) {
  const depth = new _M0TPB8MutLocalGiE(1);
  const k = new _M0TPB8MutLocalGiE(open + 1 | 0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, k.val) === 92) {
        k.val = k.val + 2 | 0;
        continue;
      }
      if (_M0MPC15array5Array2atGcE(line, k.val) === 91) {
        depth.val = depth.val + 1 | 0;
      } else {
        if (_M0MPC15array5Array2atGcE(line, k.val) === 93) {
          depth.val = depth.val - 1 | 0;
          if (depth.val === 0) {
            return k.val;
          }
        }
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark19collect__lint__defs(lines, link_defs, footnote_defs) {
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const line = _bind$2[_];
      _L: {
        const indent = _M0FP212yuxuan_2dfan8moonmark22count__leading__spaces(line);
        if (indent > 3 || (indent >= _M0MPC15array5Array6lengthGcE(line) || _M0FP212yuxuan_2dfan8moonmark15is__blank__line(line))) {
          break _L;
        }
        if (_M0MPC15array5Array2atGcE(line, indent) !== 91) {
          break _L;
        }
        let end;
        _L$2: {
          _L$3: {
            const _bind$3 = _M0FP212yuxuan_2dfan8moonmark16find__label__end(line, indent);
            if (_bind$3 === undefined) {
            } else {
              const _Some = _bind$3;
              const _end = _Some;
              end = _end;
              break _L$3;
            }
            break _L$2;
          }
          const label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, indent + 1 | 0, end));
          const k = new _M0TPB8MutLocalGiE(end + 1 | 0);
          while (true) {
            if (k.val < _M0MPC15array5Array6lengthGcE(line) && (_M0MPC15array5Array2atGcE(line, k.val) === 32 || _M0MPC15array5Array2atGcE(line, k.val) === 9)) {
              k.val = k.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (k.val >= _M0MPC15array5Array6lengthGcE(line) || _M0MPC15array5Array2atGcE(line, k.val) !== 58) {
            break _L;
          }
          if (_M0MPC16string6String11has__prefix(label, new _M0TPC16string10StringView("^", 0, 1))) {
            const name = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(label, 1, label.length));
            if (_M0IP016_24default__implPB2Eq10not__equalGsE(name, "")) {
              _M0MPB3Map3setGsbE(footnote_defs, name, true);
            }
          } else {
            const norm = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(_M0MPC16string6String9to__array(label)));
            if (_M0IP016_24default__implPB2Eq10not__equalGsE(norm, "")) {
              _M0MPB3Map3setGsbE(link_defs, norm, true);
            }
          }
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark17is__quoted__title(s) {
  const chars = _M0MPC16string6String9to__array(s);
  if (_M0MPC15array5Array6lengthGcE(chars) < 2) {
    return false;
  }
  const first = _M0MPC15array5Array2atGcE(chars, 0);
  const last = _M0MPC15array5Array2atGcE(chars, _M0MPC15array5Array6lengthGcE(chars) - 1 | 0);
  return first === 34 && last === 34 || (first === 39 && last === 39 || first === 40 && last === 41);
}
function _M0FP212yuxuan_2dfan8moonmark19check__inline__dest(inside, label, is_image, lineno, issues) {
  const kind = is_image ? "Image" : "Link";
  const trimmed = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(inside, undefined));
  if (trimmed === "") {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "empty-link", `${kind} \"${label}\" has an empty destination`));
    return undefined;
  }
  if (_M0MPC16string6String11has__prefix(trimmed, new _M0TPC16string10StringView("<", 0, 1))) {
    const chars = _M0MPC16string6String9to__array(trimmed);
    const close = new _M0TPB8MutLocalGiE(-1);
    const k = new _M0TPB8MutLocalGiE(1);
    while (true) {
      if (k.val < _M0MPC15array5Array6lengthGcE(chars)) {
        if (_M0MPC15array5Array2atGcE(chars, k.val) === 62) {
          close.val = k.val;
          break;
        }
        k.val = k.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (close.val < 0) {
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "malformed-link", `${kind} \"${label}\" has an unclosed angle-bracket destination`));
      return undefined;
    }
    const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, close.val + 1 | 0, _M0MPC15array5Array6lengthGcE(chars))), undefined));
    if (_M0IP016_24default__implPB2Eq10not__equalGsE(rest, "") && !_M0FP212yuxuan_2dfan8moonmark17is__quoted__title(rest)) {
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "malformed-link", `${kind} \"${label}\" has unexpected text after its destination`));
    }
    return undefined;
  }
  const chars = _M0MPC16string6String9to__array(trimmed);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(chars) && (_M0MPC15array5Array2atGcE(chars, k.val) !== 32 && _M0MPC15array5Array2atGcE(chars, k.val) !== 9)) {
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, k.val, _M0MPC15array5Array6lengthGcE(chars))), undefined));
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(rest, "") && !_M0FP212yuxuan_2dfan8moonmark17is__quoted__title(rest)) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "malformed-link", `${kind} \"${label}\" has a destination with an unquoted space`));
    return;
  } else {
    return;
  }
}
function _M0FP212yuxuan_2dfan8moonmark23find__inline__dest__end(line, open) {
  const depth = new _M0TPB8MutLocalGiE(1);
  const k = new _M0TPB8MutLocalGiE(open + 1 | 0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, k.val) === 40) {
        depth.val = depth.val + 1 | 0;
      } else {
        if (_M0MPC15array5Array2atGcE(line, k.val) === 41) {
          depth.val = depth.val - 1 | 0;
          if (depth.val === 0) {
            return k.val;
          }
        }
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP212yuxuan_2dfan8moonmark16skip__code__span(line, i) {
  const n = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(i);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, k.val) === 96) {
      n.val = n.val + 1 | 0;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const j = new _M0TPB8MutLocalGiE(k.val);
  while (true) {
    if (j.val < _M0MPC15array5Array6lengthGcE(line)) {
      if (_M0MPC15array5Array2atGcE(line, j.val) === 96) {
        const m = new _M0TPB8MutLocalGiE(0);
        const l = new _M0TPB8MutLocalGiE(j.val);
        while (true) {
          if (l.val < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, l.val) === 96) {
            m.val = m.val + 1 | 0;
            l.val = l.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (m.val === n.val) {
          return l.val;
        }
        j.val = l.val;
      } else {
        j.val = j.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return i;
}
function _M0FP212yuxuan_2dfan8moonmark17scan__line__links(line, lineno, link_defs, footnote_defs, opts, issues) {
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(line)) {
      const c = _M0MPC15array5Array2atGcE(line, i.val);
      if (c === 96) {
        const next = _M0FP212yuxuan_2dfan8moonmark16skip__code__span(line, i.val);
        i.val = next === i.val ? i.val + 1 | 0 : next;
        continue;
      }
      if (c === 91 && (i.val === 0 || _M0MPC15array5Array2atGcE(line, i.val - 1 | 0) !== 92)) {
        const is_image = i.val > 0 && _M0MPC15array5Array2atGcE(line, i.val - 1 | 0) === 33;
        let end;
        _L: {
          _L$2: {
            const _bind = _M0FP212yuxuan_2dfan8moonmark16find__label__end(line, i.val);
            if (_bind === undefined) {
              i.val = i.val + 1 | 0;
            } else {
              const _Some = _bind;
              const _end = _Some;
              end = _end;
              break _L$2;
            }
            break _L;
          }
          const label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, i.val + 1 | 0, end));
          if (_M0MPC16string6String11has__prefix(label, new _M0TPC16string10StringView("^", 0, 1))) {
            const name = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(label, 1, label.length));
            if (opts.footnotes && (_M0IP016_24default__implPB2Eq10not__equalGsE(name, "") && !_M0MPB3Map8containsGsbE(footnote_defs, name))) {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "undefined-footnote", `Footnote reference [^${name}] has no definition`));
            }
            i.val = end + 1 | 0;
            continue;
          }
          if ((end + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, end + 1 | 0) === 40) {
            let close;
            _L$3: {
              _L$4: {
                const _bind = _M0FP212yuxuan_2dfan8moonmark23find__inline__dest__end(line, end + 1 | 0);
                if (_bind === undefined) {
                  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "malformed-link", `${is_image ? "Image" : "Link"} \"${label}\" has an unclosed destination`));
                  i.val = end + 1 | 0;
                } else {
                  const _Some = _bind;
                  const _close = _Some;
                  close = _close;
                  break _L$4;
                }
                break _L$3;
              }
              const inside = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, end + 2 | 0, close));
              _M0FP212yuxuan_2dfan8moonmark19check__inline__dest(inside, label, is_image, lineno, issues);
              i.val = close + 1 | 0;
            }
            continue;
          }
          if ((end + 1 | 0) < _M0MPC15array5Array6lengthGcE(line) && _M0MPC15array5Array2atGcE(line, end + 1 | 0) === 91) {
            let end2;
            _L$3: {
              _L$4: {
                const _bind = _M0FP212yuxuan_2dfan8moonmark16find__label__end(line, end + 1 | 0);
                if (_bind === undefined) {
                  i.val = end + 1 | 0;
                } else {
                  const _Some = _bind;
                  const _end2 = _Some;
                  end2 = _end2;
                  break _L$4;
                }
                break _L$3;
              }
              const ref_label = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(line, end + 2 | 0, end2));
              const key = ref_label === "" ? label : ref_label;
              const norm = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark16normalize__label(_M0MPC16string6String9to__array(key)));
              if (_M0IP016_24default__implPB2Eq10not__equalGsE(norm, "") && !_M0MPB3Map8containsGsbE(link_defs, norm)) {
                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "undefined-ref", `Reference link \"${label}\" points at undefined label \"${key}\"`));
              }
              i.val = end2 + 1 | 0;
            }
            continue;
          }
          i.val = end + 1 | 0;
        }
        continue;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark19lint__with__options(input, opts) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(input);
  const issues = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9LintIssueE([], 0);
  const _bind = [];
  const link_defs = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind, 0, 0), undefined);
  const _bind$2 = [];
  const footnote_defs = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$2, 0, 0), undefined);
  _M0FP212yuxuan_2dfan8moonmark19collect__lint__defs(lines, link_defs, footnote_defs);
  const in_fence = new _M0TPB8MutLocalGbE(false);
  const fence_char = new _M0TPB8MutLocalGcE(96);
  const fence_len = new _M0TPB8MutLocalGiE(0);
  const fence_start = new _M0TPB8MutLocalGiE(0);
  const prev_heading = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(lines)) {
      const line = _M0MPC15array5Array2atGUiiEE(lines, i.val);
      const lineno = i.val + 1 | 0;
      if (in_fence.val) {
        if (_M0FP212yuxuan_2dfan8moonmark16is__fence__close(line, fence_char.val, fence_len.val)) {
          in_fence.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      let ch;
      let len;
      _L: {
        _L$2: {
          const _bind$3 = _M0FP212yuxuan_2dfan8moonmark11fence__open(line);
          if (_bind$3 === undefined) {
          } else {
            const _Some = _bind$3;
            const _x = _Some;
            const _ch = _x._0;
            const _len = _x._1;
            ch = _ch;
            len = _len;
            break _L$2;
          }
          break _L;
        }
        in_fence.val = true;
        fence_char.val = ch;
        fence_len.val = len;
        fence_start.val = lineno;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (opts.tables && (i.val === 0 || _M0FP212yuxuan_2dfan8moonmark15is__blank__line(_M0MPC15array5Array2atGUiiEE(lines, i.val - 1 | 0)))) {
        let end;
        _L$2: {
          _L$3: {
            const _bind$3 = _M0FP212yuxuan_2dfan8moonmark10try__table(lines, i.val, _M0MPC15array5Array6lengthGUiiEE(lines));
            if (_bind$3 === undefined) {
            } else {
              const _Some = _bind$3;
              const _x = _Some;
              const _end = _x._1;
              end = _end;
              break _L$3;
            }
            break _L$2;
          }
          const header_len = _M0MPC15array5Array6lengthGUiiEE(_M0FP212yuxuan_2dfan8moonmark19split__table__cells(_M0MPC15array5Array2atGUiiEE(lines, i.val)));
          const j = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
          while (true) {
            if (j.val < end) {
              const n = _M0MPC15array5Array6lengthGUiiEE(_M0FP212yuxuan_2dfan8moonmark19split__table__cells(_M0MPC15array5Array2atGUiiEE(lines, j.val)));
              if (n !== header_len) {
                _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(j.val + 1 | 0, "table-columns", `Table row has ${_M0MPC13int3Int18to__string_2einner(n, 10)} cell(s), but the header has ${_M0MPC13int3Int18to__string_2einner(header_len, 10)}`));
              }
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          i.val = end;
          continue;
        }
      }
      let level;
      _L$2: {
        _L$3: {
          const _bind$3 = _M0FP212yuxuan_2dfan8moonmark19atx__heading__level(line);
          if (_bind$3 === undefined) {
          } else {
            const _Some = _bind$3;
            const _level = _Some;
            level = _level;
            break _L$3;
          }
          break _L$2;
        }
        if (prev_heading.val > 0 && level > (prev_heading.val + 1 | 0)) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(lineno, "heading-jump", `Heading jumps from H${_M0MPC13int3Int18to__string_2einner(prev_heading.val, 10)} to H${_M0MPC13int3Int18to__string_2einner(level, 10)} (skips H${_M0MPC13int3Int18to__string_2einner(prev_heading.val + 1 | 0, 10)})`));
        }
        prev_heading.val = level;
      }
      _M0FP212yuxuan_2dfan8moonmark17scan__line__links(line, lineno, link_defs, footnote_defs, opts, issues);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (in_fence.val) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(issues, new _M0TP212yuxuan_2dfan8moonmark9LintIssue(fence_start.val, "unclosed-code-fence", "Code fence opened here is never closed"));
  }
  const s = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (s.val < _M0MPC15array5Array6lengthGUiiEE(issues)) {
      const cur = _M0MPC15array5Array2atGUiiEE(issues, s.val);
      const t = new _M0TPB8MutLocalGiE(s.val);
      while (true) {
        if (t.val > 0 && _M0MPC15array5Array2atGUiiEE(issues, t.val - 1 | 0).line > cur.line) {
          _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(issues, t.val, _M0MPC15array5Array2atGUiiEE(issues, t.val - 1 | 0));
          t.val = t.val - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array3setGRP212yuxuan_2dfan8moonmark6InlineE(issues, t.val, cur);
      s.val = s.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return issues;
}
function _M0FP212yuxuan_2dfan8moonmark27lint__report__with__options(input, opts) {
  const issues = _M0FP212yuxuan_2dfan8moonmark19lint__with__options(input, opts);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  if (_M0MPC15array5Array6lengthGUiiEE(issues) === 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "moonmark lint: no issues found\n");
    return _M0MPB13StringBuilder10to__string(sb);
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `moonmark lint: ${_M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array6lengthGUiiEE(issues), 10)} issue(s)\n`);
  const _bind = issues.len;
  const _bind$2 = issues.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const issue = _bind$2[_];
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `line ${_M0MPC13int3Int18to__string_2einner(issue.line, 10)} [${issue.rule}] ${issue.message}\n`);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark12lint__report(input) {
  return _M0FP212yuxuan_2dfan8moonmark27lint__report__with__options(input, _M0FP212yuxuan_2dfan8moonmark12gfm__options());
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self) {
  return self.pos >= _M0MPC15array5Array6lengthGcE(self.chars);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGiE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGiRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGRP212yuxuan_2dfan8moonmark9JsonValueE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, msg) {
  const line = new _M0TPB8MutLocalGiE(1);
  const col = new _M0TPB8MutLocalGiE(1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < self.pos && i.val < _M0MPC15array5Array6lengthGcE(self.chars)) {
      if (_M0MPC15array5Array2atGcE(self.chars, i.val) === 10) {
        line.val = line.val + 1 | 0;
        col.val = 1;
      } else {
        col.val = col.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(`${msg} (line ${_M0MPC13int3Int18to__string_2einner(line.val, 10)}, column ${_M0MPC13int3Int18to__string_2einner(col.val, 10)})`));
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser3new(input) {
  return new _M0TP212yuxuan_2dfan8moonmark10JsonParser(_M0MPC16string6String9to__array(input), 0, 0);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser6expect(self, word) {
  const w = _M0MPC16string6String9to__array(word);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(w)) {
      if ((self.pos + i.val | 0) >= _M0MPC15array5Array6lengthGcE(self.chars) || _M0MPC15array5Array2atGcE(self.chars, self.pos + i.val | 0) !== _M0MPC15array5Array2atGcE(w, i.val)) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, `expected '${word}'`);
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  self.pos = self.pos + _M0MPC15array5Array6lengthGcE(w) | 0;
  return new _M0DTPC16result6ResultGuRPC15error5ErrorE2Ok(undefined);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self) {
  return _M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self) ? -1 : _M0MPC15array5Array2atGcE(self.chars, self.pos);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self) {
  while (true) {
    if (!_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self)) {
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        self.pos = self.pos + 1 | 0;
      } else {
        return;
      }
      continue;
    } else {
      return;
    }
  }
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__number(self) {
  const start = self.pos;
  const negative = new _M0TPB8MutLocalGbE(false);
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self), 45)) {
    negative.val = true;
    self.pos = self.pos + 1 | 0;
  }
  _L: {
    _L$2: {
      let c;
      _L$3: {
        _L$4: {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
          if (_bind === -1) {
            break _L$2;
          } else {
            const _Some = _bind;
            const _x = _Some;
            if (_x === 48) {
              self.pos = self.pos + 1 | 0;
            } else {
              if (_x >= 49 && _x <= 57) {
                c = _x;
                break _L$4;
              } else {
                break _L$2;
              }
            }
          }
          break _L$3;
        }
        while (true) {
          if (!_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) >= 48 && _M0MPC15array5Array2atGcE(self.chars, self.pos) <= 57)) {
            self.pos = self.pos + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      break _L;
    }
    const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "invalid number");
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  const is_float = new _M0TPB8MutLocalGbE(false);
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self), 46)) {
    is_float.val = true;
    self.pos = self.pos + 1 | 0;
    _L$2: {
      _L$3: {
        let c;
        _L$4: {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
          if (_bind === -1) {
            break _L$3;
          } else {
            const _Some = _bind;
            const _c = _Some;
            if (_c >= 48 && _c <= 57) {
              c = _c;
              break _L$4;
            } else {
              break _L$3;
            }
          }
        }
        break _L$2;
      }
      const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected digit after decimal point");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
    while (true) {
      if (!_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) >= 48 && _M0MPC15array5Array2atGcE(self.chars, self.pos) <= 57)) {
        self.pos = self.pos + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  _L$2: {
    _L$3: {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
      if (_bind === -1) {
      } else {
        const _Some = _bind;
        const _x = _Some;
        switch (_x) {
          case 101: {
            break _L$3;
          }
          case 69: {
            break _L$3;
          }
        }
      }
      break _L$2;
    }
    is_float.val = true;
    self.pos = self.pos + 1 | 0;
    _L$4: {
      _L$5: {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
        if (_bind === -1) {
        } else {
          const _Some = _bind;
          const _x = _Some;
          switch (_x) {
            case 43: {
              break _L$5;
            }
            case 45: {
              break _L$5;
            }
          }
        }
        break _L$4;
      }
      self.pos = self.pos + 1 | 0;
    }
    _L$5: {
      _L$6: {
        let c;
        _L$7: {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
          if (_bind === -1) {
            break _L$6;
          } else {
            const _Some = _bind;
            const _c = _Some;
            if (_c >= 48 && _c <= 57) {
              c = _c;
              break _L$7;
            } else {
              break _L$6;
            }
          }
        }
        break _L$5;
      }
      const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected digit in exponent");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
    while (true) {
      if (!_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) >= 48 && _M0MPC15array5Array2atGcE(self.chars, self.pos) <= 57)) {
        self.pos = self.pos + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  const text = _M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(self.chars, start, self.pos));
  if (!is_float.val) {
    let n;
    _L$3: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark21parse__int64__checked(text, 10);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _n = _Ok._0;
        n = _n;
        break _L$3;
      } else {
        let f;
        _L$4: {
          const _bind$2 = _M0FP212yuxuan_2dfan8moonmark22parse__double__checked(text);
          if (_bind$2.$tag === 1) {
            const _Ok = _bind$2;
            const _f = _Ok._0;
            f = _f;
            break _L$4;
          } else {
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(negative.val ? -1 / 0 : 1 / 0));
          }
        }
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(f));
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue3Int(n));
  } else {
    let f;
    _L$3: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark22parse__double__checked(text);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _f = _Ok._0;
        f = _f;
        break _L$3;
      } else {
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(negative.val ? -1 / 0 : 1 / 0));
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(f));
  }
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser11parse__hex4(self) {
  const value = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < 4) {
      if (_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self)) {
        const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "truncated \\u escape in string");
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          return _bind;
        }
      }
      const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      let d;
      if (c >= 48 && c <= 57) {
        d = c - 48 | 0;
      } else {
        if (c >= 97 && c <= 102) {
          d = (c - 97 | 0) + 10 | 0;
        } else {
          if (c >= 65 && c <= 70) {
            d = (c - 65 | 0) + 10 | 0;
          } else {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGiE(self, "invalid hex digit in \\u escape");
            if (_bind.$tag === 1) {
              const _ok = _bind;
              d = _ok._0;
            } else {
              return _bind;
            }
          }
        }
      }
      value.val = (Math.imul(value.val, 16) | 0) + d | 0;
      self.pos = self.pos + 1 | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGiRPC15error5ErrorE2Ok(value.val);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__string(self) {
  self.pos = self.pos + 1 | 0;
  const out = new _M0TPB5ArrayGcE([], 0);
  _L: while (true) {
    if (_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self)) {
      const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "unterminated string");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
    const c = _M0MPC15array5Array2atGcE(self.chars, self.pos);
    self.pos = self.pos + 1 | 0;
    switch (c) {
      case 34: {
        break _L;
      }
      case 92: {
        if (_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self)) {
          const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "unterminated escape in string");
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        }
        const e = _M0MPC15array5Array2atGcE(self.chars, self.pos);
        self.pos = self.pos + 1 | 0;
        switch (e) {
          case 34: {
            _M0MPC15array5Array4pushGcE(out, 34);
            break;
          }
          case 92: {
            _M0MPC15array5Array4pushGcE(out, 92);
            break;
          }
          case 47: {
            _M0MPC15array5Array4pushGcE(out, 47);
            break;
          }
          case 98: {
            _M0MPC15array5Array4pushGcE(out, 8);
            break;
          }
          case 102: {
            _M0MPC15array5Array4pushGcE(out, 12);
            break;
          }
          case 110: {
            _M0MPC15array5Array4pushGcE(out, 10);
            break;
          }
          case 114: {
            _M0MPC15array5Array4pushGcE(out, 13);
            break;
          }
          case 116: {
            _M0MPC15array5Array4pushGcE(out, 9);
            break;
          }
          case 117: {
            const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser11parse__hex4(self);
            let unit;
            if (_bind.$tag === 1) {
              const _ok = _bind;
              unit = _ok._0;
            } else {
              return _bind;
            }
            if (unit >= 55296 && unit <= 56319) {
              if ((self.pos + 1 | 0) < _M0MPC15array5Array6lengthGcE(self.chars) && (_M0MPC15array5Array2atGcE(self.chars, self.pos) === 92 && _M0MPC15array5Array2atGcE(self.chars, self.pos + 1 | 0) === 117)) {
                self.pos = self.pos + 2 | 0;
                const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser11parse__hex4(self);
                let low;
                if (_bind$2.$tag === 1) {
                  const _ok = _bind$2;
                  low = _ok._0;
                } else {
                  return _bind$2;
                }
                if (low < 56320 || low > 57343) {
                  const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "high surrogate not followed by low surrogate");
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
                const cp = (65536 + ((unit - 55296 | 0) << 10) | 0) + (low - 56320 | 0) | 0;
                _M0MPC15array5Array4pushGcE(out, _M0FP212yuxuan_2dfan8moonmark13int__to__char(cp));
              } else {
                const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "lone high surrogate in string");
                if (_bind$2.$tag === 1) {
                  const _ok = _bind$2;
                  _ok._0;
                } else {
                  return _bind$2;
                }
              }
            } else {
              if (unit >= 56320 && unit <= 57343) {
                const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "lone low surrogate in string");
                if (_bind$2.$tag === 1) {
                  const _ok = _bind$2;
                  _ok._0;
                } else {
                  return _bind$2;
                }
              } else {
                _M0MPC15array5Array4pushGcE(out, _M0FP212yuxuan_2dfan8moonmark13int__to__char(unit));
              }
            }
            break;
          }
          default: {
            const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "invalid escape in string");
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              _ok._0;
            } else {
              return _bind$2;
            }
          }
        }
        break;
      }
      default: {
        if (c < 32) {
          const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "unescaped control character in string");
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            _ok._0;
          } else {
            return _bind$3;
          }
        }
        _M0MPC15array5Array4pushGcE(out, c);
      }
    }
    continue;
  }
  return new _M0DTPC16result6ResultGsRPC15error5ErrorE2Ok(_M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len)));
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__value(self) {
  if (_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(self)) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "unexpected end of input");
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  if (self.depth >= _M0FP212yuxuan_2dfan8moonmark16json__max__depth) {
    const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "nesting too deep (over 1000 levels)");
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  self.depth = self.depth + 1 | 0;
  let value;
  let c;
  _L: {
    _L$2: {
      const _bind = _M0MPC15array5Array2atGcE(self.chars, self.pos);
      switch (_bind) {
        case 123: {
          const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__object(self);
          if (_bind$2.$tag === 1) {
            const _ok = _bind$2;
            value = _ok._0;
          } else {
            return _bind$2;
          }
          break;
        }
        case 91: {
          const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__array(self);
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            value = _ok._0;
          } else {
            return _bind$3;
          }
          break;
        }
        case 34: {
          const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__string(self);
          let _tmp;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp = _ok._0;
          } else {
            return _bind$4;
          }
          value = new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6String(_tmp);
          break;
        }
        case 116: {
          const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10JsonParser6expect(self, "true");
          if (_bind$5.$tag === 1) {
            const _ok = _bind$5;
            _ok._0;
          } else {
            return _bind$5;
          }
          value = new _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Bool(true);
          break;
        }
        case 102: {
          const _bind$6 = _M0MP212yuxuan_2dfan8moonmark10JsonParser6expect(self, "false");
          if (_bind$6.$tag === 1) {
            const _ok = _bind$6;
            _ok._0;
          } else {
            return _bind$6;
          }
          value = new _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Bool(false);
          break;
        }
        case 110: {
          const _bind$7 = _M0MP212yuxuan_2dfan8moonmark10JsonParser6expect(self, "null");
          if (_bind$7.$tag === 1) {
            const _ok = _bind$7;
            _ok._0;
          } else {
            return _bind$7;
          }
          value = _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Null__;
          break;
        }
        case 45: {
          const _bind$8 = _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__number(self);
          if (_bind$8.$tag === 1) {
            const _ok = _bind$8;
            value = _ok._0;
          } else {
            return _bind$8;
          }
          break;
        }
        default: {
          if (_bind >= 48 && _bind <= 57) {
            c = _bind;
            break _L$2;
          } else {
            const _bind$9 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGRP212yuxuan_2dfan8moonmark9JsonValueE(self, "unexpected character");
            if (_bind$9.$tag === 1) {
              const _ok = _bind$9;
              value = _ok._0;
            } else {
              return _bind$9;
            }
          }
        }
      }
      break _L;
    }
    const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__number(self);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      value = _ok._0;
    } else {
      return _bind;
    }
  }
  self.depth = self.depth - 1 | 0;
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(value);
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__array(self) {
  self.pos = self.pos + 1 | 0;
  const items = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9JsonValueE([], 0);
  _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
  const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
  if (_bind === -1) {
  } else {
    const _Some = _bind;
    const _x = _Some;
    if (_x === 93) {
      self.pos = self.pos + 1 | 0;
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Array(items));
    }
  }
  _L: while (true) {
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__value(self);
    let _tmp;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _tmp = _ok._0;
    } else {
      return _bind$2;
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(items, _tmp);
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    _L$2: {
      const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
      if (_bind$3 === -1) {
        break _L$2;
      } else {
        const _Some = _bind$3;
        const _x = _Some;
        switch (_x) {
          case 44: {
            self.pos = self.pos + 1 | 0;
            continue _L;
          }
          case 93: {
            self.pos = self.pos + 1 | 0;
            break _L;
          }
          default: {
            break _L$2;
          }
        }
      }
    }
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected ',' or ']' in array");
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Array(items));
}
function _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__object(self) {
  self.pos = self.pos + 1 | 0;
  const _bind = [];
  const table = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9JsonValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind, 0, 0), undefined);
  _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
  const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
  if (_bind$2 === -1) {
  } else {
    const _Some = _bind$2;
    const _x = _Some;
    if (_x === 125) {
      self.pos = self.pos + 1 | 0;
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6Object(table));
    }
  }
  _L: while (true) {
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    _L$2: {
      _L$3: {
        const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
        if (_bind$3 === -1) {
          break _L$3;
        } else {
          const _Some = _bind$3;
          const _x = _Some;
          if (_x === 34) {
          } else {
            break _L$3;
          }
        }
        break _L$2;
      }
      const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected string object key");
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _ok._0;
      } else {
        return _bind$3;
      }
    }
    const _bind$3 = _M0MP212yuxuan_2dfan8moonmark10JsonParser13parse__string(self);
    let key;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      key = _ok._0;
    } else {
      return _bind$3;
    }
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    _L$3: {
      _L$4: {
        const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
        if (_bind$4 === -1) {
          break _L$4;
        } else {
          const _Some = _bind$4;
          const _x = _Some;
          if (_x === 58) {
            self.pos = self.pos + 1 | 0;
          } else {
            break _L$4;
          }
        }
        break _L$3;
      }
      const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected ':' after object key");
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _ok._0;
      } else {
        return _bind$4;
      }
    }
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    const _bind$4 = _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__value(self);
    let value;
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      value = _ok._0;
    } else {
      return _bind$4;
    }
    _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9JsonValueE(table, key, value);
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(self);
    _L$4: {
      const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4peek(self);
      if (_bind$5 === -1) {
        break _L$4;
      } else {
        const _Some = _bind$5;
        const _x = _Some;
        switch (_x) {
          case 44: {
            self.pos = self.pos + 1 | 0;
            continue _L;
          }
          case 125: {
            self.pos = self.pos + 1 | 0;
            break _L;
          }
          default: {
            break _L$4;
          }
        }
      }
    }
    const _bind$5 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(self, "expected ',' or '}' in object");
    if (_bind$5.$tag === 1) {
      const _ok = _bind$5;
      _ok._0;
    } else {
      return _bind$5;
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6Object(table));
}
function _M0FP212yuxuan_2dfan8moonmark11json__parse(input) {
  const parser = _M0MP212yuxuan_2dfan8moonmark10JsonParser3new(input);
  let _try_err;
  _L: {
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(parser);
    const _bind = _M0MP212yuxuan_2dfan8moonmark10JsonParser12parse__value(parser);
    let value;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      value = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    _M0MP212yuxuan_2dfan8moonmark10JsonParser8skip__ws(parser);
    if (!_M0MP212yuxuan_2dfan8moonmark10JsonParser3eof(parser)) {
      const _bind$2 = _M0MP212yuxuan_2dfan8moonmark10JsonParser4failGuE(parser, "trailing characters after top-level value");
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        const _err = _bind$2;
        _try_err = _err._0;
        break _L;
      }
    }
    return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE2Ok(value);
  }
  let err;
  _L$2: {
    let msg;
    _L$3: {
      if (_try_err.$tag === 0) {
        const _Failure = _try_err;
        const _msg = _Failure._0;
        msg = _msg;
        break _L$3;
      } else {
        err = _try_err;
        break _L$2;
      }
    }
    return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err(msg);
  }
  return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err(_M0FP15Error10to__string(err));
}
function _M0FP212yuxuan_2dfan8moonmark19format__json__float(f) {
  if (f !== f || (f === 1 / 0 || f === -1 / 0)) {
    return "null";
  }
  if (f === 0 && 1 / f < 0) {
    return "-0.0";
  }
  const s = String(f);
  return _M0MPC16string6String8contains(s, new _M0TPC16string10StringView(".", 0, 1)) || (_M0MPC16string6String8contains(s, new _M0TPC16string10StringView("e", 0, 1)) || _M0MPC16string6String8contains(s, new _M0TPC16string10StringView("E", 0, 1))) ? s : `${s}.0`;
}
function _M0FP212yuxuan_2dfan8moonmark28json__write__escaped__string(out, s) {
  const chars = _M0MPC16string6String9to__array(s);
  const needs_escape = new _M0TPB8MutLocalGbE(false);
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c === 34 || (c === 92 || c < 32)) {
        needs_escape.val = true;
        break;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGcE(out, 34);
  if (!needs_escape.val) {
    const _bind$3 = chars.len;
    const _bind$4 = chars.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const c = _bind$4[_];
        _M0MPC15array5Array4pushGcE(out, c);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  } else {
    const _bind$3 = chars.len;
    const _bind$4 = chars.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const c = _bind$4[_];
        switch (c) {
          case 34: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\\"");
            break;
          }
          case 92: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\\\");
            break;
          }
          case 8: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\b");
            break;
          }
          case 12: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\f");
            break;
          }
          case 10: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\n");
            break;
          }
          case 13: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\r");
            break;
          }
          case 9: {
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\t");
            break;
          }
          default: {
            if (c < 32) {
              _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "\\u00");
              const hex = _M0MPC16string6String9to__array("0123456789abcdef");
              const code = c;
              if (16 === 0) {
                $panic();
              }
              _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, code / 16 | 0));
              if (16 === 0) {
                $panic();
              }
              _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(hex, code % 16 | 0));
            } else {
              _M0MPC15array5Array4pushGcE(out, c);
            }
          }
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  _M0MPC15array5Array4pushGcE(out, 34);
}
function _M0FP212yuxuan_2dfan8moonmark18json__write__value(out, value) {
  let table;
  _L: {
    let items;
    _L$2: {
      let s;
      _L$3: {
        let f;
        _L$4: {
          let n;
          _L$5: {
            let b;
            _L$6: {
              switch (value.$tag) {
                case 0: {
                  _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, "null");
                  return;
                }
                case 1: {
                  const _Bool = value;
                  const _b = _Bool._0;
                  b = _b;
                  break _L$6;
                }
                case 2: {
                  const _Int = value;
                  const _n = _Int._0;
                  n = _n;
                  break _L$5;
                }
                case 3: {
                  const _Float = value;
                  const _f = _Float._0;
                  f = _f;
                  break _L$4;
                }
                case 4: {
                  const _String = value;
                  const _s = _String._0;
                  s = _s;
                  break _L$3;
                }
                case 5: {
                  const _Array = value;
                  const _items = _Array._0;
                  items = _items;
                  break _L$2;
                }
                default: {
                  const _Object = value;
                  const _table = _Object._0;
                  table = _table;
                  break _L;
                }
              }
            }
            _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, b ? "true" : "false");
            return;
          }
          _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0MPC15int645Int6418to__string_2einner(n, 10));
          return;
        }
        _M0FP212yuxuan_2dfan8moonmark19push__string__chars(out, _M0FP212yuxuan_2dfan8moonmark19format__json__float(f));
        return;
      }
      _M0FP212yuxuan_2dfan8moonmark28json__write__escaped__string(out, s);
      return;
    }
    _M0MPC15array5Array4pushGcE(out, 91);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
        if (i.val > 0) {
          _M0MPC15array5Array4pushGcE(out, 44);
        }
        _M0FP212yuxuan_2dfan8moonmark18json__write__value(out, _M0MPC15array5Array2atGUiiEE(items, i.val));
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC15array5Array4pushGcE(out, 93);
    return;
  }
  const keys = new _M0TPB5ArrayGsE([], 0);
  const _it = _M0MPB3Map4keysGssE(table);
  while (true) {
    let k;
    _L$2: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _k = _Some;
        k = _k;
        break _L$2;
      }
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(keys, k);
    continue;
  }
  _M0MPC15array5Array8sort__byGsE(keys, _M0FP212yuxuan_2dfan8moonmark21compare__strings__lex);
  _M0MPC15array5Array4pushGcE(out, 123);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(keys)) {
      if (i.val > 0) {
        _M0MPC15array5Array4pushGcE(out, 44);
      }
      _M0FP212yuxuan_2dfan8moonmark28json__write__escaped__string(out, _M0MPC15array5Array2atGUiiEE(keys, i.val));
      _M0MPC15array5Array4pushGcE(out, 58);
      let v;
      _L$2: {
        _L$3: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(table, _M0MPC15array5Array2atGUiiEE(keys, i.val));
          if (_bind === undefined) {
          } else {
            const _Some = _bind;
            const _v = _Some;
            v = _v;
            break _L$3;
          }
          break _L$2;
        }
        _M0FP212yuxuan_2dfan8moonmark18json__write__value(out, v);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGcE(out, 125);
}
function _M0FP212yuxuan_2dfan8moonmark15json__serialize(value) {
  const out = new _M0TPB5ArrayGcE([], 0);
  _M0FP212yuxuan_2dfan8moonmark18json__write__value(out, value);
  return _M0MPC16string6String11from__array(new _M0TPB9ArrayViewGcE(out.buf, 0, out.len));
}
function _M0FP212yuxuan_2dfan8moonmark11json__equal(a, b) {
  let xs;
  let ys;
  _L: {
    let xs$2;
    let ys$2;
    _L$2: {
      let x;
      let y;
      _L$3: {
        let x$2;
        let y$2;
        _L$4: {
          let x$3;
          let y$3;
          _L$5: {
            let x$4;
            let y$4;
            _L$6: {
              let x$5;
              let y$5;
              _L$7: {
                let x$6;
                let y$6;
                _L$8: {
                  switch (a.$tag) {
                    case 0: {
                      if (b.$tag === 0) {
                        return true;
                      } else {
                        return false;
                      }
                    }
                    case 1: {
                      const _Bool = a;
                      const _x = _Bool._0;
                      if (b.$tag === 1) {
                        const _Bool$2 = b;
                        const _y = _Bool$2._0;
                        x$6 = _x;
                        y$6 = _y;
                        break _L$8;
                      } else {
                        return false;
                      }
                    }
                    case 2: {
                      const _Int = a;
                      const _x$2 = _Int._0;
                      switch (b.$tag) {
                        case 2: {
                          const _Int$2 = b;
                          const _y = _Int$2._0;
                          x$5 = _x$2;
                          y$5 = _y;
                          break _L$7;
                        }
                        case 3: {
                          const _Float = b;
                          const _y$2 = _Float._0;
                          x$3 = _x$2;
                          y$3 = _y$2;
                          break _L$5;
                        }
                        default: {
                          return false;
                        }
                      }
                    }
                    case 3: {
                      const _Float$2 = a;
                      const _x$3 = _Float$2._0;
                      switch (b.$tag) {
                        case 3: {
                          const _Float$3 = b;
                          const _y$3 = _Float$3._0;
                          x$4 = _x$3;
                          y$4 = _y$3;
                          break _L$6;
                        }
                        case 2: {
                          const _Int$3 = b;
                          const _y$4 = _Int$3._0;
                          x$2 = _x$3;
                          y$2 = _y$4;
                          break _L$4;
                        }
                        default: {
                          return false;
                        }
                      }
                    }
                    case 4: {
                      const _String = a;
                      const _x$4 = _String._0;
                      if (b.$tag === 4) {
                        const _String$2 = b;
                        const _y$5 = _String$2._0;
                        x = _x$4;
                        y = _y$5;
                        break _L$3;
                      } else {
                        return false;
                      }
                    }
                    case 5: {
                      const _Array = a;
                      const _xs = _Array._0;
                      if (b.$tag === 5) {
                        const _Array$2 = b;
                        const _ys = _Array$2._0;
                        xs$2 = _xs;
                        ys$2 = _ys;
                        break _L$2;
                      } else {
                        return false;
                      }
                    }
                    default: {
                      const _Object = a;
                      const _xs$2 = _Object._0;
                      if (b.$tag === 6) {
                        const _Object$2 = b;
                        const _ys = _Object$2._0;
                        xs = _xs$2;
                        ys = _ys;
                        break _L;
                      } else {
                        return false;
                      }
                    }
                  }
                }
                return x$6 === y$6;
              }
              return BigInt.asUintN(64, x$5) === BigInt.asUintN(64, y$5);
            }
            return x$4 === y$4;
          }
          return $f64_convert_i64(BigInt.asIntN(64, x$3)) === y$3;
        }
        return x$2 === $f64_convert_i64(BigInt.asIntN(64, y$2));
      }
      return x === y;
    }
    if (_M0MPC15array5Array6lengthGUiiEE(xs$2) !== _M0MPC15array5Array6lengthGUiiEE(ys$2)) {
      return false;
    }
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(xs$2)) {
        if (!_M0FP212yuxuan_2dfan8moonmark11json__equal(_M0MPC15array5Array2atGUiiEE(xs$2, i.val), _M0MPC15array5Array2atGUiiEE(ys$2, i.val))) {
          return false;
        }
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return true;
  }
  const count_x = new _M0TPB8MutLocalGiE(0);
  const _it = _M0MPB3Map4keysGssE(xs);
  while (true) {
    let k;
    _L$2: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _k = _Some;
        k = _k;
        break _L$2;
      }
    }
    count_x.val = count_x.val + 1 | 0;
    _L$3: {
      _L$4: {
        let x;
        let y;
        _L$5: {
          const _bind = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(xs, k);
          const _bind$2 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(ys, k);
          if (_bind === undefined) {
            break _L$4;
          } else {
            const _Some = _bind;
            const _x = _Some;
            if (_bind$2 === undefined) {
              break _L$4;
            } else {
              const _Some$2 = _bind$2;
              const _y = _Some$2;
              x = _x;
              y = _y;
              break _L$5;
            }
          }
        }
        if (!_M0FP212yuxuan_2dfan8moonmark11json__equal(x, y)) {
          return false;
        }
        break _L$3;
      }
      return false;
    }
    continue;
  }
  const count_y = new _M0TPB8MutLocalGiE(0);
  const _it$2 = _M0MPB3Map4keysGssE(ys);
  while (true) {
    const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it$2);
    if (_bind === undefined) {
      break;
    } else {
      count_y.val = count_y.val + 1 | 0;
      continue;
    }
  }
  return count_x.val === count_y.val;
}
function _M0FP212yuxuan_2dfan8moonmark22bench__json__parse__ms(input, count) {
  const start = _M0FPC15bench23monotonic__clock__start();
  const keeper = _M0MPC15bench5Bench5Bench();
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < count) {
      let v;
      _L: {
        _L$2: {
          const _bind = _M0FP212yuxuan_2dfan8moonmark11json__parse(input);
          if (_bind.$tag === 1) {
            const _Ok = _bind;
            const _v = _Ok._0;
            v = _v;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15bench5Bench4keepGsE(keeper, v);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPC15bench21monotonic__clock__end(start) / 1000;
}
function _M0FP212yuxuan_2dfan8moonmark14extra__options() {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(true, true, true, true, true, true, true, false, true, false, true, false);
}
function _M0FP212yuxuan_2dfan8moonmark13math__options() {
  return new _M0TP212yuxuan_2dfan8moonmark7Options(true, true, true, true, true, true, true, false, true, false, true, true);
}
function _M0FP212yuxuan_2dfan8moonmark11join__cells(cells) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = cells.len;
  const _bind$2 = cells.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const cell = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, " | ");
      }
      first.val = false;
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(cell));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark11block__text(b) {
  let terms;
  let definitions;
  _L: {
    let headers;
    let rows;
    _L$2: {
      let items;
      _L$3: {
        let inner;
        _L$4: {
          let content;
          _L$5: {
            let content$2;
            _L$6: {
              let content$3;
              _L$7: {
                let text;
                _L$8: {
                  let text$2;
                  _L$9: {
                    switch (b.$tag) {
                      case 0: {
                        const _Heading = b;
                        const _text = _Heading._1;
                        text$2 = _text;
                        break _L$9;
                      }
                      case 1: {
                        const _Paragraph = b;
                        const _text$2 = _Paragraph._0;
                        text = _text$2;
                        break _L$8;
                      }
                      case 2: {
                        const _CodeBlock = b;
                        const _content = _CodeBlock._0;
                        content$3 = _content;
                        break _L$7;
                      }
                      case 3: {
                        const _HtmlBlock = b;
                        const _content$2 = _HtmlBlock._0;
                        content$2 = _content$2;
                        break _L$6;
                      }
                      case 9: {
                        const _MathBlock = b;
                        const _content$3 = _MathBlock._0;
                        content = _content$3;
                        break _L$5;
                      }
                      case 4: {
                        return "---";
                      }
                      case 5: {
                        const _BlockQuote = b;
                        const _inner = _BlockQuote._0;
                        inner = _inner;
                        break _L$4;
                      }
                      case 6: {
                        const _List = b;
                        const _items = _List._2;
                        items = _items;
                        break _L$3;
                      }
                      case 7: {
                        const _Table = b;
                        const _headers = _Table._0;
                        const _rows = _Table._2;
                        headers = _headers;
                        rows = _rows;
                        break _L$2;
                      }
                      default: {
                        const _DefinitionList = b;
                        const _terms = _DefinitionList._0;
                        const _definitions = _DefinitionList._1;
                        terms = _terms;
                        definitions = _definitions;
                        break _L;
                      }
                    }
                  }
                  return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(text$2);
                }
                return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(text);
              }
              return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(content$3);
            }
            return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(content$2);
          }
          return _M0FP212yuxuan_2dfan8moonmark17chars__to__string(content);
        }
        return _M0FP212yuxuan_2dfan8moonmark18join__block__texts(inner);
      }
      const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const first = new _M0TPB8MutLocalGbE(true);
      const _bind = items.len;
      const _bind$2 = items.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind) {
          const item = _bind$2[_];
          if (!first.val) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
          }
          first.val = false;
          _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark18join__block__texts(item));
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return _M0MPB13StringBuilder10to__string(sb);
    }
    const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark11join__cells(headers));
    const _bind = rows.len;
    const _bind$2 = rows.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const row = _bind$2[_];
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
        _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark11join__cells(row));
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _M0MPB13StringBuilder10to__string(sb);
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = terms.len;
  const _bind$2 = terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const term = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      }
      first.val = false;
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(term));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = definitions.len;
  const _bind$4 = definitions.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const definition = _bind$4[_];
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(definition));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark18join__block__texts(blocks) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      }
      first.val = false;
      _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark11block__text(b));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark16block__signature(b) {
  let ordered;
  _L: {
    let info;
    _L$2: {
      let level;
      _L$3: {
        switch (b.$tag) {
          case 0: {
            const _Heading = b;
            const _level = _Heading._0;
            level = _level;
            break _L$3;
          }
          case 1: {
            return `p:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
          case 2: {
            const _CodeBlock = b;
            const _info = _CodeBlock._1;
            info = _info;
            break _L$2;
          }
          case 3: {
            return `html:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
          case 4: {
            return "hr:";
          }
          case 5: {
            return `quote:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
          case 6: {
            const _List = b;
            const _ordered = _List._0;
            ordered = _ordered;
            break _L;
          }
          case 7: {
            return `table:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
          case 8: {
            return `dl:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
          default: {
            return `math:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
          }
        }
      }
      return `h${_M0MPC13int3Int18to__string_2einner(level, 10)}:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
    }
    return `code:${info}:${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
  }
  return `${ordered ? "ol:" : "ul:"}${_M0FP212yuxuan_2dfan8moonmark11block__text(b)}`;
}
function _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(b) {
  let ordered;
  _L: {
    let level;
    _L$2: {
      switch (b.$tag) {
        case 0: {
          const _Heading = b;
          const _level = _Heading._0;
          level = _level;
          break _L$2;
        }
        case 1: {
          return "p";
        }
        case 2: {
          return "code";
        }
        case 3: {
          return "html";
        }
        case 4: {
          return "hr";
        }
        case 5: {
          return "quote";
        }
        case 6: {
          const _List = b;
          const _ordered = _List._0;
          ordered = _ordered;
          break _L;
        }
        case 7: {
          return "table";
        }
        case 8: {
          return "dl";
        }
        default: {
          return "math";
        }
      }
    }
    return `h${_M0MPC13int3Int18to__string_2einner(level, 10)}`;
  }
  return ordered ? "ol" : "ul";
}
function _M0FP212yuxuan_2dfan8moonmark16can__pair__words(a, b) {
  let ba;
  _L: {
    if (a === undefined) {
      return false;
    } else {
      const _Some = a;
      const _ba = _Some;
      ba = _ba;
      break _L;
    }
  }
  let bb;
  _L$2: {
    if (b === undefined) {
      return false;
    } else {
      const _Some = b;
      const _bb = _Some;
      bb = _bb;
      break _L$2;
    }
  }
  const tag = _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(ba);
  return tag === _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(bb) && (tag === "p" || (tag === "quote" || (tag === "ul" || (tag === "ol" || (tag === "math" || _M0MPC16string6String11has__prefix(tag, new _M0TPC16string10StringView("h", 0, 1)))))));
}
function _M0FP212yuxuan_2dfan8moonmark8is__kind(kind, expected) {
  switch (kind) {
    case 0: {
      if (expected === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (expected === 1) {
        return true;
      } else {
        return false;
      }
    }
    case 2: {
      if (expected === 2) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (expected === 3) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0FP212yuxuan_2dfan8moonmark10lcs__table(a, b) {
  const n = _M0MPC15array5Array6lengthGUiiEE(a);
  const m = _M0MPC15array5Array6lengthGUiiEE(b);
  const dp = new _M0TPB5ArrayGRPB5ArrayGiEE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val <= n) {
      const row = new _M0TPB5ArrayGiE([], 0);
      const j = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (j.val <= m) {
          _M0MPC15array5Array4pushGiE(row, 0);
          j.val = j.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(dp, row);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const x = new _M0TPB8MutLocalGiE(n - 1 | 0);
  while (true) {
    if (x.val >= 0) {
      const y = new _M0TPB8MutLocalGiE(m - 1 | 0);
      while (true) {
        if (y.val >= 0) {
          const row = _M0MPC15array5Array2atGUiiEE(dp, x.val);
          if (_M0MPC15array5Array2atGUiiEE(a, x.val) === _M0MPC15array5Array2atGUiiEE(b, y.val)) {
            _M0MPC15array5Array3setGiE(row, y.val, _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, x.val + 1 | 0), y.val + 1 | 0) + 1 | 0);
          } else {
            const down = _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, x.val + 1 | 0), y.val);
            const right = _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, x.val), y.val + 1 | 0);
            _M0MPC15array5Array3setGiE(row, y.val, down >= right ? down : right);
          }
          y.val = y.val - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      x.val = x.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return dp;
}
function _M0FP212yuxuan_2dfan8moonmark13align__blocks(blocks_a, blocks_b) {
  const sigs_a = new _M0TPB5ArrayGsE([], 0);
  const _bind = blocks_a.len;
  const _bind$2 = blocks_a.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(sigs_a, _M0FP212yuxuan_2dfan8moonmark16block__signature(b));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const sigs_b = new _M0TPB5ArrayGsE([], 0);
  const _bind$3 = blocks_b.len;
  const _bind$4 = blocks_b.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const b = _bind$4[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(sigs_b, _M0FP212yuxuan_2dfan8moonmark16block__signature(b));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const dp = _M0FP212yuxuan_2dfan8moonmark10lcs__table(sigs_a, sigs_b);
  const raw = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7AlignedE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  const j = new _M0TPB8MutLocalGiE(0);
  const n = _M0MPC15array5Array6lengthGUiiEE(sigs_a);
  const m = _M0MPC15array5Array6lengthGUiiEE(sigs_b);
  while (true) {
    if (i.val < n || j.val < m) {
      if (i.val < n && (j.val < m && _M0MPC15array5Array2atGUiiEE(sigs_a, i.val) === _M0MPC15array5Array2atGUiiEE(sigs_b, j.val))) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, new _M0TP212yuxuan_2dfan8moonmark7Aligned(2, _M0MPC15array5Array2atGUiiEE(blocks_a, i.val), _M0MPC15array5Array2atGUiiEE(blocks_b, j.val)));
        i.val = i.val + 1 | 0;
        j.val = j.val + 1 | 0;
      } else {
        if (j.val < m && (i.val >= n || _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val), j.val + 1 | 0) > _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val + 1 | 0), j.val))) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, new _M0TP212yuxuan_2dfan8moonmark7Aligned(0, undefined, _M0MPC15array5Array2atGUiiEE(blocks_b, j.val)));
          j.val = j.val + 1 | 0;
        } else {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, new _M0TP212yuxuan_2dfan8moonmark7Aligned(1, _M0MPC15array5Array2atGUiiEE(blocks_a, i.val), undefined));
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  const pairs = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7AlignedE([], 0);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(raw)) {
      if ((k.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(raw) && (_M0FP212yuxuan_2dfan8moonmark8is__kind(_M0MPC15array5Array2atGUiiEE(raw, k.val).kind, 1) && (_M0FP212yuxuan_2dfan8moonmark8is__kind(_M0MPC15array5Array2atGUiiEE(raw, k.val + 1 | 0).kind, 0) && _M0FP212yuxuan_2dfan8moonmark16can__pair__words(_M0MPC15array5Array2atGUiiEE(raw, k.val).a, _M0MPC15array5Array2atGUiiEE(raw, k.val + 1 | 0).b)))) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(pairs, new _M0TP212yuxuan_2dfan8moonmark7Aligned(3, _M0MPC15array5Array2atGUiiEE(raw, k.val).a, _M0MPC15array5Array2atGUiiEE(raw, k.val + 1 | 0).b));
        k.val = k.val + 2 | 0;
      } else {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(pairs, _M0MPC15array5Array2atGUiiEE(raw, k.val));
        k.val = k.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  return pairs;
}
function _M0FP212yuxuan_2dfan8moonmark17diff__entry__text(b) {
  const text = _M0FP212yuxuan_2dfan8moonmark11block__text(b);
  const chars = _M0MPC16string6String9to__array(text);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGcE(chars) && _M0MPC15array5Array2atGcE(chars, i.val) !== 10) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP212yuxuan_2dfan8moonmark17chars__to__string(_M0FP212yuxuan_2dfan8moonmark10sub__chars(chars, 0, i.val)), undefined));
}
function _M0FP212yuxuan_2dfan8moonmark17list__item__parts(items_a, items_b) {
  const texts_a = new _M0TPB5ArrayGsE([], 0);
  const _bind = items_a.len;
  const _bind$2 = items_a.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const item = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(texts_a, _M0FP212yuxuan_2dfan8moonmark18join__block__texts(item));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const texts_b = new _M0TPB5ArrayGsE([], 0);
  const _bind$3 = items_b.len;
  const _bind$4 = items_b.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const item = _bind$4[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(texts_b, _M0FP212yuxuan_2dfan8moonmark18join__block__texts(item));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const dp = _M0FP212yuxuan_2dfan8moonmark10lcs__table(texts_a, texts_b);
  const raw = new _M0TPB5ArrayGURP212yuxuan_2dfan8moonmark8DiffKindssEE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  const j = new _M0TPB8MutLocalGiE(0);
  const n = _M0MPC15array5Array6lengthGUiiEE(texts_a);
  const m = _M0MPC15array5Array6lengthGUiiEE(texts_b);
  while (true) {
    if (i.val < n || j.val < m) {
      if (i.val < n && (j.val < m && _M0MPC15array5Array2atGUiiEE(texts_a, i.val) === _M0MPC15array5Array2atGUiiEE(texts_b, j.val))) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, { _0: 2, _1: _M0MPC15array5Array2atGUiiEE(texts_a, i.val), _2: _M0MPC15array5Array2atGUiiEE(texts_b, j.val) });
        i.val = i.val + 1 | 0;
        j.val = j.val + 1 | 0;
      } else {
        if (j.val < m && (i.val >= n || _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val), j.val + 1 | 0) > _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val + 1 | 0), j.val))) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, { _0: 0, _1: "", _2: _M0MPC15array5Array2atGUiiEE(texts_b, j.val) });
          j.val = j.val + 1 | 0;
        } else {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(raw, { _0: 1, _1: _M0MPC15array5Array2atGUiiEE(texts_a, i.val), _2: "" });
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  const parts = new _M0TPB5ArrayGURP212yuxuan_2dfan8moonmark8DiffKindssEE([], 0);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < _M0MPC15array5Array6lengthGUiiEE(raw)) {
      if ((k.val + 1 | 0) < _M0MPC15array5Array6lengthGUiiEE(raw)) {
        let kind_a;
        _L: {
          const _bind$5 = _M0MPC15array5Array2atGUiiEE(raw, k.val);
          const _kind_a = _bind$5._0;
          kind_a = _kind_a;
          break _L;
        }
        let kind_b;
        _L$2: {
          const _bind$5 = _M0MPC15array5Array2atGUiiEE(raw, k.val + 1 | 0);
          const _kind_b = _bind$5._0;
          kind_b = _kind_b;
          break _L$2;
        }
        if (_M0FP212yuxuan_2dfan8moonmark8is__kind(kind_a, 1) && _M0FP212yuxuan_2dfan8moonmark8is__kind(kind_b, 0)) {
          let old_text;
          _L$3: {
            const _bind$5 = _M0MPC15array5Array2atGUiiEE(raw, k.val);
            const _old_text = _bind$5._1;
            old_text = _old_text;
            break _L$3;
          }
          let new_text;
          _L$4: {
            const _bind$5 = _M0MPC15array5Array2atGUiiEE(raw, k.val + 1 | 0);
            const _new_text = _bind$5._2;
            new_text = _new_text;
            break _L$4;
          }
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, { _0: 3, _1: old_text, _2: new_text });
          k.val = k.val + 2 | 0;
          continue;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, _M0MPC15array5Array2atGUiiEE(raw, k.val));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return parts;
}
function _M0FP212yuxuan_2dfan8moonmark12split__words(text) {
  const words = new _M0TPB5ArrayGsE([], 0);
  const cur = new _M0TPB8MutLocalGRPB5ArrayGcEE(new _M0TPB5ArrayGcE([], 0));
  const _bind = _M0MPC16string6String9to__array(text);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        if (_M0MPC15array5Array6lengthGcE(cur.val) > 0) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(words, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(cur.val));
          cur.val = new _M0TPB5ArrayGcE([], 0);
        }
      } else {
        _M0MPC15array5Array4pushGcE(cur.val, c);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGcE(cur.val) > 0) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(words, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(cur.val));
  }
  return words;
}
function _M0FP212yuxuan_2dfan8moonmark17word__diff__parts(old, new$$) {
  const words_a = _M0FP212yuxuan_2dfan8moonmark12split__words(old);
  const words_b = _M0FP212yuxuan_2dfan8moonmark12split__words(new$$);
  const dp = _M0FP212yuxuan_2dfan8moonmark10lcs__table(words_a, words_b);
  const parts = new _M0TPB5ArrayGUisEE([], 0);
  const i = new _M0TPB8MutLocalGiE(0);
  const j = new _M0TPB8MutLocalGiE(0);
  const n = _M0MPC15array5Array6lengthGUiiEE(words_a);
  const m = _M0MPC15array5Array6lengthGUiiEE(words_b);
  while (true) {
    if (i.val < n || j.val < m) {
      if (i.val < n && (j.val < m && _M0MPC15array5Array2atGUiiEE(words_a, i.val) === _M0MPC15array5Array2atGUiiEE(words_b, j.val))) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, { _0: 0, _1: _M0MPC15array5Array2atGUiiEE(words_a, i.val) });
        i.val = i.val + 1 | 0;
        j.val = j.val + 1 | 0;
      } else {
        if (j.val < m && (i.val >= n || _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val), j.val + 1 | 0) > _M0MPC15array5Array2atGiE(_M0MPC15array5Array2atGUiiEE(dp, i.val + 1 | 0), j.val))) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, { _0: 2, _1: _M0MPC15array5Array2atGUiiEE(words_b, j.val) });
          j.val = j.val + 1 | 0;
        } else {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(parts, { _0: 1, _1: _M0MPC15array5Array2atGUiiEE(words_a, i.val) });
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return parts;
}
function _M0FP212yuxuan_2dfan8moonmark16word__diff__text(old, new$$) {
  const parts = _M0FP212yuxuan_2dfan8moonmark17word__diff__parts(old, new$$);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let kind;
      let word;
      _L: {
        const _kind = _foreach_element._0;
        const _word = _foreach_element._1;
        kind = _kind;
        word = _word;
        break _L;
      }
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, " ");
      }
      first.val = false;
      switch (kind) {
        case 0: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, word);
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `[-${word}-]`);
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `{+${word}+}`);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark17diff__list__items(items_a, items_b) {
  const parts = _M0FP212yuxuan_2dfan8moonmark17list__item__parts(items_a, items_b);
  const entries = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9DiffEntryE([], 0);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let old_text;
      let kind;
      let new_text;
      _L: {
        const _kind = _foreach_element._0;
        const _old_text = _foreach_element._1;
        const _new_text = _foreach_element._2;
        old_text = _old_text;
        kind = _kind;
        new_text = _new_text;
        break _L;
      }
      switch (kind) {
        case 2: {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(2, old_text, "li"));
          break;
        }
        case 0: {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(0, new_text, "li"));
          break;
        }
        case 1: {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(1, old_text, "li"));
          break;
        }
        default: {
          _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(3, _M0FP212yuxuan_2dfan8moonmark16word__diff__text(old_text, new_text), "li"));
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return entries;
}
function _M0FP212yuxuan_2dfan8moonmark15list__items__of(b) {
  if (b.$tag === 6) {
    const _List = b;
    const _items = _List._2;
    return _items;
  } else {
    return new _M0TPB5ArrayGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE([], 0);
  }
}
function _M0FP212yuxuan_2dfan8moonmark18diff__block__lists(blocks_a, blocks_b) {
  const pairs = _M0FP212yuxuan_2dfan8moonmark13align__blocks(blocks_a, blocks_b);
  const entries = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9DiffEntryE([], 0);
  const _bind = pairs.len;
  const _bind$2 = pairs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      const _bind$3 = p.kind;
      switch (_bind$3) {
        case 2: {
          let blk;
          _L: {
            _L$2: {
              const _bind$4 = p.a;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk = _blk;
                break _L$2;
              }
              break _L;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(2, _M0FP212yuxuan_2dfan8moonmark17diff__entry__text(blk), _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(blk)));
          }
          break;
        }
        case 0: {
          let blk$2;
          _L$2: {
            _L$3: {
              const _bind$4 = p.b;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk$2 = _blk;
                break _L$3;
              }
              break _L$2;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(0, _M0FP212yuxuan_2dfan8moonmark17diff__entry__text(blk$2), _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(blk$2)));
          }
          break;
        }
        case 1: {
          let blk$3;
          _L$3: {
            _L$4: {
              const _bind$4 = p.a;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk$3 = _blk;
                break _L$4;
              }
              break _L$3;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(1, _M0FP212yuxuan_2dfan8moonmark17diff__entry__text(blk$3), _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(blk$3)));
          }
          break;
        }
        default: {
          let ba;
          let bb;
          _L$4: {
            _L$5: {
              const _bind$4 = p.a;
              const _bind$5 = p.b;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _ba = _Some;
                if (_bind$5 === undefined) {
                } else {
                  const _Some$2 = _bind$5;
                  const _bb = _Some$2;
                  ba = _ba;
                  bb = _bb;
                  break _L$5;
                }
              }
              break _L$4;
            }
            const tag = _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(ba);
            if (tag === "ul" || tag === "ol") {
              const _bind$4 = _M0FP212yuxuan_2dfan8moonmark17diff__list__items(_M0FP212yuxuan_2dfan8moonmark15list__items__of(ba), _M0FP212yuxuan_2dfan8moonmark15list__items__of(bb));
              const _bind$5 = _bind$4.len;
              const _bind$6 = _bind$4.buf;
              let _tmp$2 = 0;
              while (true) {
                const _$2 = _tmp$2;
                if (_$2 < _bind$5) {
                  const e = _bind$6[_$2];
                  _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, e);
                  _tmp$2 = _$2 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
            } else {
              _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(entries, new _M0TP212yuxuan_2dfan8moonmark9DiffEntry(3, _M0FP212yuxuan_2dfan8moonmark16word__diff__text(_M0FP212yuxuan_2dfan8moonmark11block__text(ba), _M0FP212yuxuan_2dfan8moonmark11block__text(bb)), tag));
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return entries;
}
function _M0FP212yuxuan_2dfan8moonmark30diff__documents__with__options(a, b, opts) {
  let blocks_a;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(a, opts);
    const _blocks_a = _bind._0;
    blocks_a = _blocks_a;
    break _L;
  }
  let blocks_b;
  _L$2: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(b, opts);
    const _blocks_b = _bind._0;
    blocks_b = _blocks_b;
    break _L$2;
  }
  return _M0FP212yuxuan_2dfan8moonmark18diff__block__lists(blocks_a, blocks_b);
}
function _M0FP212yuxuan_2dfan8moonmark12diff__counts(entries) {
  const added = new _M0TPB8MutLocalGiE(0);
  const removed = new _M0TPB8MutLocalGiE(0);
  const unchanged = new _M0TPB8MutLocalGiE(0);
  const changed = new _M0TPB8MutLocalGiE(0);
  const _bind = entries.len;
  const _bind$2 = entries.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = _bind$2[_];
      const _bind$3 = e.kind;
      switch (_bind$3) {
        case 0: {
          added.val = added.val + 1 | 0;
          break;
        }
        case 1: {
          removed.val = removed.val + 1 | 0;
          break;
        }
        case 2: {
          unchanged.val = unchanged.val + 1 | 0;
          break;
        }
        default: {
          changed.val = changed.val + 1 | 0;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: added.val, _1: removed.val, _2: unchanged.val, _3: changed.val };
}
function _M0FP212yuxuan_2dfan8moonmark27diff__report__with__options(a, b, opts) {
  const entries = _M0FP212yuxuan_2dfan8moonmark30diff__documents__with__options(a, b, opts);
  let unchanged;
  let added;
  let removed;
  let changed;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark12diff__counts(entries);
    const _added = _bind._0;
    const _removed = _bind._1;
    const _unchanged = _bind._2;
    const _changed = _bind._3;
    unchanged = _unchanged;
    added = _added;
    removed = _removed;
    changed = _changed;
    break _L;
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `diff: ${_M0MPC13int3Int18to__string_2einner(added, 10)} added, ${_M0MPC13int3Int18to__string_2einner(removed, 10)} removed, ${_M0MPC13int3Int18to__string_2einner(unchanged, 10)} unchanged, ${_M0MPC13int3Int18to__string_2einner(changed, 10)} changed\n`);
  const _bind = entries.len;
  const _bind$2 = entries.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = _bind$2[_];
      const _bind$3 = e.kind;
      switch (_bind$3) {
        case 0: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `+ ${e.text}\n`);
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `- ${e.text}\n`);
          break;
        }
        case 2: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `  ${e.text}\n`);
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `~ ${e.text}\n`);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark16word__diff__html(old, new$$) {
  const parts = _M0FP212yuxuan_2dfan8moonmark17word__diff__parts(old, new$$);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let kind;
      let word;
      _L: {
        const _kind = _foreach_element._0;
        const _word = _foreach_element._1;
        kind = _kind;
        word = _word;
        break _L;
      }
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, " ");
      }
      first.val = false;
      switch (kind) {
        case 0: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark17escape__text__str(word));
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<span class=\"diff-word-removed\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(word)}</span>`);
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<span class=\"diff-word-added\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(word)}</span>`);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark16list__word__html(items_a, items_b, ordered) {
  const parts = _M0FP212yuxuan_2dfan8moonmark17list__item__parts(items_a, items_b);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, ordered ? "<ol>\n" : "<ul>\n");
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let old_text;
      let kind;
      let new_text;
      _L: {
        const _kind = _foreach_element._0;
        const _old_text = _foreach_element._1;
        const _new_text = _foreach_element._2;
        old_text = _old_text;
        kind = _kind;
        new_text = _new_text;
        break _L;
      }
      switch (kind) {
        case 2: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li>${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(old_text)}</li>\n`);
          break;
        }
        case 0: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li><span class=\"diff-word-added\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(new_text)}</span></li>\n`);
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li><span class=\"diff-word-removed\">${_M0FP212yuxuan_2dfan8moonmark17escape__text__str(old_text)}</span></li>\n`);
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, `<li>${_M0FP212yuxuan_2dfan8moonmark16word__diff__html(old_text, new_text)}</li>\n`);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, ordered ? "</ol>\n" : "</ul>\n");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark19render__word__block(a, b) {
  const words = _M0FP212yuxuan_2dfan8moonmark16word__diff__html(_M0FP212yuxuan_2dfan8moonmark11block__text(a), _M0FP212yuxuan_2dfan8moonmark11block__text(b));
  let level;
  _L: {
    switch (a.$tag) {
      case 0: {
        const _Heading = a;
        const _level = _Heading._0;
        level = _level;
        break _L;
      }
      case 1: {
        return `<p>${words}</p>\n`;
      }
      case 5: {
        return `<blockquote>\n<p>${words}</p>\n</blockquote>\n`;
      }
      default: {
        return `<p>${words}</p>\n`;
      }
    }
  }
  return `<h${_M0MPC13int3Int18to__string_2einner(level, 10)}>${words}</h${_M0MPC13int3Int18to__string_2einner(level, 10)}>\n`;
}
function _M0FP212yuxuan_2dfan8moonmark25diff__html__with__options(a, b, opts) {
  let blocks_a;
  let refs_a;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(a, opts);
    const _blocks_a = _bind._0;
    const _refs_a = _bind._1;
    blocks_a = _blocks_a;
    refs_a = _refs_a;
    break _L;
  }
  let blocks_b;
  let refs_b;
  _L$2: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark30parse__document__with__options(b, opts);
    const _blocks_b = _bind._0;
    const _refs_b = _bind._1;
    blocks_b = _blocks_b;
    refs_b = _refs_b;
    break _L$2;
  }
  const pairs = _M0FP212yuxuan_2dfan8moonmark13align__blocks(blocks_a, blocks_b);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = pairs.len;
  const _bind$2 = pairs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      const _bind$3 = p.kind;
      switch (_bind$3) {
        case 2: {
          let blk;
          _L$3: {
            _L$4: {
              const _bind$4 = p.a;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk = _blk;
                break _L$4;
              }
              break _L$3;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark16render__document(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE([blk], 1), refs_a));
          }
          break;
        }
        case 0: {
          let blk$2;
          _L$4: {
            _L$5: {
              const _bind$4 = p.b;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk$2 = _blk;
                break _L$5;
              }
              break _L$4;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "<div class=\"diff-added\">\n");
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark16render__document(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE([blk$2], 1), refs_b));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "</div>\n");
          }
          break;
        }
        case 1: {
          let blk$3;
          _L$5: {
            _L$6: {
              const _bind$4 = p.a;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _blk = _Some;
                blk$3 = _blk;
                break _L$6;
              }
              break _L$5;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "<div class=\"diff-removed\">\n");
            _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark16render__document(new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockE([blk$3], 1), refs_a));
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "</div>\n");
          }
          break;
        }
        default: {
          let ba;
          let bb;
          _L$6: {
            _L$7: {
              const _bind$4 = p.a;
              const _bind$5 = p.b;
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _ba = _Some;
                if (_bind$5 === undefined) {
                } else {
                  const _Some$2 = _bind$5;
                  const _bb = _Some$2;
                  ba = _ba;
                  bb = _bb;
                  break _L$7;
                }
              }
              break _L$6;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "<div class=\"diff-changed\">\n");
            if (_M0FP212yuxuan_2dfan8moonmark16block__kind__tag(ba) === "ul" || _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(ba) === "ol") {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark16list__word__html(_M0FP212yuxuan_2dfan8moonmark15list__items__of(ba), _M0FP212yuxuan_2dfan8moonmark15list__items__of(bb), _M0FP212yuxuan_2dfan8moonmark16block__kind__tag(ba) === "ol"));
            } else {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0FP212yuxuan_2dfan8moonmark19render__word__block(ba, bb));
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, "</div>\n");
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP212yuxuan_2dfan8moonmark13fail__convertGuE(msg) {
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(msg));
}
function _M0FP212yuxuan_2dfan8moonmark13fail__convertGRP212yuxuan_2dfan8moonmark9TomlValueE(msg) {
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(msg));
}
function _M0FP212yuxuan_2dfan8moonmark21json__value__to__toml(value, path) {
  let table;
  _L: {
    let items;
    _L$2: {
      let s;
      _L$3: {
        let f;
        _L$4: {
          let n;
          _L$5: {
            let b;
            _L$6: {
              switch (value.$tag) {
                case 0: {
                  return _M0FP212yuxuan_2dfan8moonmark13fail__convertGRP212yuxuan_2dfan8moonmark9TomlValueE(`null value has no TOML representation (key: ${path})`);
                }
                case 1: {
                  const _Bool = value;
                  const _b = _Bool._0;
                  b = _b;
                  break _L$6;
                }
                case 2: {
                  const _Int = value;
                  const _n = _Int._0;
                  n = _n;
                  break _L$5;
                }
                case 3: {
                  const _Float = value;
                  const _f = _Float._0;
                  f = _f;
                  break _L$4;
                }
                case 4: {
                  const _String = value;
                  const _s = _String._0;
                  s = _s;
                  break _L$3;
                }
                case 5: {
                  const _Array = value;
                  const _items = _Array._0;
                  items = _items;
                  break _L$2;
                }
                default: {
                  const _Object = value;
                  const _table = _Object._0;
                  table = _table;
                  break _L;
                }
              }
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Boolean(b));
          }
          return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue7Integer(n));
        }
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Float(f));
      }
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue6String(s));
    }
    const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9TomlValueE([], 0);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
        const _bind = _M0FP212yuxuan_2dfan8moonmark21json__value__to__toml(_M0MPC15array5Array2atGUiiEE(items, i.val), `${path}[${_M0MPC13int3Int18to__string_2einner(i.val, 10)}]`);
        let _tmp;
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _tmp = _ok._0;
        } else {
          return _bind;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, _tmp);
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Array(out));
  }
  const _bind = [];
  const out = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map4keysGssE(table);
  while (true) {
    let k;
    _L$2: {
      const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind$2 === undefined) {
        break;
      } else {
        const _Some = _bind$2;
        const _k = _Some;
        k = _k;
        break _L$2;
      }
    }
    let v;
    _L$3: {
      _L$4: {
        const _bind$2 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(table, k);
        if (_bind$2 === undefined) {
        } else {
          const _Some = _bind$2;
          const _v = _Some;
          v = _v;
          break _L$4;
        }
        break _L$3;
      }
      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark21json__value__to__toml(v, `${path}.${k}`);
      let _tmp;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _tmp = _ok._0;
      } else {
        return _bind$2;
      }
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(out, k, _tmp);
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9TomlValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(out));
}
function _M0FP212yuxuan_2dfan8moonmark14json__to__toml(value) {
  let table;
  _L: {
    if (value.$tag === 6) {
      const _Object = value;
      const _table = _Object._0;
      table = _table;
      break _L;
    } else {
      return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err("JSON top-level value must be an object to convert to TOML");
    }
  }
  let _try_err;
  _L$2: {
    const _bind = [];
    const out = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9TomlValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9TomlValueEE(_bind, 0, 0), undefined);
    const _it = _M0MPB3Map4keysGssE(table);
    while (true) {
      let k;
      _L$3: {
        const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
        if (_bind$2 === undefined) {
          break;
        } else {
          const _Some = _bind$2;
          const _k = _Some;
          k = _k;
          break _L$3;
        }
      }
      let v;
      _L$4: {
        _L$5: {
          const _bind$2 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9JsonValueE(table, k);
          if (_bind$2 === undefined) {
          } else {
            const _Some = _bind$2;
            const _v = _Some;
            v = _v;
            break _L$5;
          }
          break _L$4;
        }
        const _bind$2 = _M0FP212yuxuan_2dfan8moonmark21json__value__to__toml(v, k);
        let _tmp;
        if (_bind$2.$tag === 1) {
          const _ok = _bind$2;
          _tmp = _ok._0;
        } else {
          const _err = _bind$2;
          _try_err = _err._0;
          break _L$2;
        }
        _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9TomlValueE(out, k, _tmp);
      }
      continue;
    }
    return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE2Ok(out);
  }
  let err;
  _L$3: {
    let msg;
    _L$4: {
      if (_try_err.$tag === 0) {
        const _Failure = _try_err;
        const _msg = _Failure._0;
        msg = _msg;
        break _L$4;
      } else {
        err = _try_err;
        break _L$3;
      }
    }
    return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err(msg);
  }
  return new _M0DTPB6ResultGRPB3MapGsRP212yuxuan_2dfan8moonmark9TomlValueEsE3Err(_M0FP15Error10to__string(err));
}
function _M0FP212yuxuan_2dfan8moonmark16join__toml__path(path, key) {
  return path === "" ? key : `${path}.${key}`;
}
function _M0FP212yuxuan_2dfan8moonmark32toml__value__to__json__or__raise(value, path) {
  let table;
  _L: {
    let items;
    _L$2: {
      let s;
      _L$3: {
        let b;
        _L$4: {
          let f;
          _L$5: {
            let n;
            _L$6: {
              let s$2;
              _L$7: {
                switch (value.$tag) {
                  case 0: {
                    const _String = value;
                    const _s = _String._0;
                    s$2 = _s;
                    break _L$7;
                  }
                  case 1: {
                    const _Integer = value;
                    const _n = _Integer._0;
                    n = _n;
                    break _L$6;
                  }
                  case 2: {
                    const _Float = value;
                    const _f = _Float._0;
                    f = _f;
                    break _L$5;
                  }
                  case 3: {
                    const _Boolean = value;
                    const _b = _Boolean._0;
                    b = _b;
                    break _L$4;
                  }
                  case 4: {
                    const _Datetime = value;
                    const _s$2 = _Datetime._0;
                    s = _s$2;
                    break _L$3;
                  }
                  case 5: {
                    const _Array = value;
                    const _items = _Array._0;
                    items = _items;
                    break _L$2;
                  }
                  default: {
                    const _Table = value;
                    const _table = _Table._0;
                    table = _table;
                    break _L;
                  }
                }
              }
              return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6String(s$2));
            }
            return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue3Int(n));
          }
          if (f !== f || (f === 1 / 0 || f === -1 / 0)) {
            const _bind = _M0FP212yuxuan_2dfan8moonmark13fail__convertGuE(`TOML float inf/-inf/nan has no JSON representation (key: ${path})`);
            if (_bind.$tag === 1) {
              const _ok = _bind;
              _ok._0;
            } else {
              return _bind;
            }
          }
          return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Float(f));
        }
        return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue4Bool(b));
      }
      return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6String(s));
    }
    const out = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark9JsonValueE([], 0);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < _M0MPC15array5Array6lengthGUiiEE(items)) {
        const _bind = _M0FP212yuxuan_2dfan8moonmark32toml__value__to__json__or__raise(_M0MPC15array5Array2atGUiiEE(items, i.val), `${path}[${_M0MPC13int3Int18to__string_2einner(i.val, 10)}]`);
        let _tmp;
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _tmp = _ok._0;
        } else {
          return _bind;
        }
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(out, _tmp);
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue5Array(out));
  }
  const _bind = [];
  const out = _M0MPB3Map3MapGsRP212yuxuan_2dfan8moonmark9JsonValueE(new _M0TPB9ArrayViewGUsRP212yuxuan_2dfan8moonmark9JsonValueEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map4keysGssE(table);
  while (true) {
    let k;
    _L$2: {
      const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind$2 === undefined) {
        break;
      } else {
        const _Some = _bind$2;
        const _k = _Some;
        k = _k;
        break _L$2;
      }
    }
    let v;
    _L$3: {
      _L$4: {
        const _bind$2 = _M0MPB3Map3getGsRP212yuxuan_2dfan8moonmark9TomlValueE(table, k);
        if (_bind$2 === undefined) {
        } else {
          const _Some = _bind$2;
          const _v = _Some;
          v = _v;
          break _L$4;
        }
        break _L$3;
      }
      const _bind$2 = _M0FP212yuxuan_2dfan8moonmark32toml__value__to__json__or__raise(v, _M0FP212yuxuan_2dfan8moonmark16join__toml__path(path, k));
      let _tmp;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _tmp = _ok._0;
      } else {
        return _bind$2;
      }
      _M0MPB3Map3setGsRP212yuxuan_2dfan8moonmark9JsonValueE(out, k, _tmp);
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRP212yuxuan_2dfan8moonmark9JsonValueRPC15error5ErrorE2Ok(new _M0DTP212yuxuan_2dfan8moonmark9JsonValue6Object(out));
}
function _M0FP212yuxuan_2dfan8moonmark21toml__value__to__json(value) {
  let _try_err;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark32toml__value__to__json__or__raise(value, "");
    let _tmp;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _tmp = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE2Ok(_tmp);
  }
  let err;
  _L$2: {
    let msg;
    _L$3: {
      if (_try_err.$tag === 0) {
        const _Failure = _try_err;
        const _msg = _Failure._0;
        msg = _msg;
        break _L$3;
      } else {
        err = _try_err;
        break _L$2;
      }
    }
    return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err(msg);
  }
  return new _M0DTPB6ResultGRP212yuxuan_2dfan8moonmark9JsonValuesE3Err(_M0FP15Error10to__string(err));
}
function _M0FP212yuxuan_2dfan8moonmark20json__to__toml__text(input) {
  let msg;
  _L: {
    let v;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11json__parse(input);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _v = _Ok._0;
        v = _v;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    let msg$2;
    _L$3: {
      let table;
      _L$4: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark14json__to__toml(v);
        if (_bind.$tag === 1) {
          const _Ok = _bind;
          const _table = _Ok._0;
          table = _table;
          break _L$4;
        } else {
          const _Err = _bind;
          const _msg = _Err._0;
          msg$2 = _msg;
          break _L$3;
        }
      }
      return new _M0DTPB6ResultGssE2Ok(_M0FP212yuxuan_2dfan8moonmark15toml__serialize(table));
    }
    return new _M0DTPB6ResultGssE3Err(msg$2);
  }
  return new _M0DTPB6ResultGssE3Err(msg);
}
function _M0FP212yuxuan_2dfan8moonmark20toml__to__json__text(input, version) {
  let msg;
  _L: {
    let table;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark20toml__parse__version(input, version);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _table = _Ok._0;
        table = _table;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    let msg$2;
    _L$3: {
      let v;
      _L$4: {
        const _bind = _M0FP212yuxuan_2dfan8moonmark21toml__value__to__json(new _M0DTP212yuxuan_2dfan8moonmark9TomlValue5Table(table));
        if (_bind.$tag === 1) {
          const _Ok = _bind;
          const _v = _Ok._0;
          v = _v;
          break _L$4;
        } else {
          const _Err = _bind;
          const _msg = _Err._0;
          msg$2 = _msg;
          break _L$3;
        }
      }
      return new _M0DTPB6ResultGssE2Ok(_M0FP212yuxuan_2dfan8moonmark15json__serialize(v));
    }
    return new _M0DTPB6ResultGssE3Err(msg$2);
  }
  return new _M0DTPB6ResultGssE3Err(msg);
}
function _M0FP212yuxuan_2dfan8moonmark26bench__json__serialize__ms(value, count) {
  const start = _M0FPC15bench23monotonic__clock__start();
  const keeper = _M0MPC15bench5Bench5Bench();
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < count) {
      _M0MPC15bench5Bench4keepGsE(keeper, _M0FP212yuxuan_2dfan8moonmark15json__serialize(value));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPC15bench21monotonic__clock__end(start) / 1000;
}
function _M0FP212yuxuan_2dfan8moonmark17analyze__document(input) {
  return _M0FP212yuxuan_2dfan8moonmark32analyze__document__with__options(input, _M0FP212yuxuan_2dfan8moonmark12gfm__options());
}
function _M0FP212yuxuan_2dfan8moonmark15analyze__report(a) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `字数：${_M0MPC13int3Int18to__string_2einner(a.words, 10)}\n`);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `字符数（不含空白）：${_M0MPC13int3Int18to__string_2einner(a.chars, 10)}\n`);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `预计阅读时长：${_M0MPC13int3Int18to__string_2einner(a.reading_minutes, 10)} 分钟\n`);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `标题：${_M0MPC13int3Int18to__string_2einner(a.headings, 10)} 个（H1 ${_M0MPC13int3Int18to__string_2einner(a.h1, 10)} / H2 ${_M0MPC13int3Int18to__string_2einner(a.h2, 10)} / H3 ${_M0MPC13int3Int18to__string_2einner(a.h3, 10)} / H4 ${_M0MPC13int3Int18to__string_2einner(a.h4, 10)} / H5 ${_M0MPC13int3Int18to__string_2einner(a.h5, 10)} / H6 ${_M0MPC13int3Int18to__string_2einner(a.h6, 10)}）\n`);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `段落：${_M0MPC13int3Int18to__string_2einner(a.paragraphs, 10)} 个\n`);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `链接：${_M0MPC13int3Int18to__string_2einner(a.links, 10)} 个，图片：${_M0MPC13int3Int18to__string_2einner(a.images, 10)} 个，代码块：${_M0MPC13int3Int18to__string_2einner(a.code_blocks, 10)} 个，表格：${_M0MPC13int3Int18to__string_2einner(a.tables, 10)} 个，列表项：${_M0MPC13int3Int18to__string_2einner(a.list_items, 10)} 个\n`);
  if (_M0MPC15array5Array6lengthGUiiEE(a.issues) === 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "标题结构：无问题\n");
  } else {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "标题结构问题：\n");
    const _bind = a.issues;
    const _bind$2 = _bind.len;
    const _bind$3 = _bind.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const issue = _bind$3[_];
        _M0IPB13StringBuilderPB6Logger13write__string(sb, `- ${issue}\n`);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP312yuxuan_2dfan8moonmark4demo12render__html(md) {
  return _M0FP212yuxuan_2dfan8moonmark6render(md);
}
function _M0FP312yuxuan_2dfan8moonmark4demo17render__html__gfm(md) {
  return _M0FP212yuxuan_2dfan8moonmark11render__gfm(md);
}
function _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, opts) {
  let html;
  let stats;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark33render__with__options__and__stats(md, opts);
    const _html = _bind._0;
    const _stats = _bind._1;
    html = _html;
    stats = _stats;
    break _L;
  }
  const ms = _M0FP212yuxuan_2dfan8moonmark17bench__render__ms(md, opts, 1);
  const _bind = [{ _0: "html", _1: _M0IPC16string6StringPC14json6ToJson8to__json(html) }, { _0: "blocks", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.blocks + 0) }, { _0: "headings", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.headings + 0) }, { _0: "links", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.links + 0) }, { _0: "images", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.images + 0) }, { _0: "code_blocks", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.code_blocks + 0) }, { _0: "list_items", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.list_items + 0) }, { _0: "tables", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(stats.tables + 0) }, { _0: "chars", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(md.length + 0) }, { _0: "ms", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(ms) }, { _0: "spec_passed", _1: _M0MPC14json4Json6number(655, undefined) }, { _0: "spec_total", _1: _M0MPC14json4Json6number(655, undefined) }, { _0: "version", _1: _M0IPC16string6StringPC14json6ToJson8to__json(_M0FP212yuxuan_2dfan8moonmark7version()) }, { _0: "spec_version", _1: _M0IPC16string6StringPC14json6ToJson8to__json(_M0FP212yuxuan_2dfan8moonmark13spec__version()) }];
  const out = _M0MPC14json4Json6object(_M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 14), undefined));
  return _M0MPC14json4Json17stringify_2einner(out, false, 0, undefined);
}
function _M0FP312yuxuan_2dfan8moonmark4demo11stats__json(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark19commonmark__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo16stats__json__gfm(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark12gfm__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo16render__html__hl(md) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(md, _M0FP212yuxuan_2dfan8moonmark15with__highlight(_M0FP212yuxuan_2dfan8moonmark19commonmark__options()));
}
function _M0FP312yuxuan_2dfan8moonmark4demo21render__html__gfm__hl(md) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(md, _M0FP212yuxuan_2dfan8moonmark15with__highlight(_M0FP212yuxuan_2dfan8moonmark12gfm__options()));
}
function _M0FP312yuxuan_2dfan8moonmark4demo15stats__json__hl(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark15with__highlight(_M0FP212yuxuan_2dfan8moonmark19commonmark__options()));
}
function _M0FP312yuxuan_2dfan8moonmark4demo20stats__json__gfm__hl(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark15with__highlight(_M0FP212yuxuan_2dfan8moonmark12gfm__options()));
}
function _M0FP312yuxuan_2dfan8moonmark4demo18lint__report__json(md) {
  return _M0FP212yuxuan_2dfan8moonmark12lint__report(md);
}
function _M0FP312yuxuan_2dfan8moonmark4demo13toc__markdown(md) {
  return _M0FP212yuxuan_2dfan8moonmark21render__toc__markdown(_M0FP212yuxuan_2dfan8moonmark19table__of__contents(md));
}
function _M0FP312yuxuan_2dfan8moonmark4demo21analyze__report__text(md) {
  return _M0FP212yuxuan_2dfan8moonmark15analyze__report(_M0FP212yuxuan_2dfan8moonmark17analyze__document(md));
}
function _M0FP312yuxuan_2dfan8moonmark4demo17toml__parse__json(toml) {
  let msg;
  _L: {
    let table;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11toml__parse(toml);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _table = _Ok._0;
        table = _table;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return _M0FP212yuxuan_2dfan8moonmark21toml__table__to__json(table);
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo21toml__parse__json__11(toml) {
  let msg;
  _L: {
    let table;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark15toml__parse__11(toml);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _table = _Ok._0;
        table = _table;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return _M0FP212yuxuan_2dfan8moonmark21toml__table__to__json(table);
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo21toml__serialize__text(toml) {
  let msg;
  _L: {
    let table;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11toml__parse(toml);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _table = _Ok._0;
        table = _table;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return _M0FP212yuxuan_2dfan8moonmark15toml__serialize(table);
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo25toml__serialize__text__11(toml) {
  let msg;
  _L: {
    let table;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark15toml__parse__11(toml);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _table = _Ok._0;
        table = _table;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return _M0FP212yuxuan_2dfan8moonmark15toml__serialize(table);
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo17json__parse__text(json) {
  let msg;
  _L: {
    let v;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11json__parse(json);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _v = _Ok._0;
        v = _v;
        break _L$2;
      } else {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L;
      }
    }
    return _M0FP212yuxuan_2dfan8moonmark15json__serialize(v);
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo17json__bench__json(json) {
  let v;
  _L: {
    let msg;
    _L$2: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11json__parse(json);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _msg = _Err._0;
        msg = _msg;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _v = _Ok._0;
        v = _v;
        break _L;
      }
    }
    return `error: ${msg}`;
  }
  const bytes = json.length;
  const parse_ms = _M0FP212yuxuan_2dfan8moonmark22bench__json__parse__ms(json, 3) / 3;
  const serialize_ms = _M0FP212yuxuan_2dfan8moonmark26bench__json__serialize__ms(v, 3) / 3;
  let roundtrip;
  let v2;
  _L$2: {
    _L$3: {
      const _bind = _M0FP212yuxuan_2dfan8moonmark11json__parse(_M0FP212yuxuan_2dfan8moonmark15json__serialize(v));
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _v2 = _Ok._0;
        v2 = _v2;
        break _L$3;
      } else {
        roundtrip = false;
      }
      break _L$2;
    }
    roundtrip = _M0FP212yuxuan_2dfan8moonmark11json__equal(v, v2);
  }
  const _bind = [{ _0: "bytes", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(bytes + 0) }, { _0: "parse_ms", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(parse_ms) }, { _0: "serialize_ms", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(serialize_ms) }, { _0: "parse_mbps", _1: _M0IPC16double6DoublePC14json6ToJson8to__json((bytes + 0) / parse_ms * 1000 / 1000000) }, { _0: "serialize_mbps", _1: _M0IPC16double6DoublePC14json6ToJson8to__json((bytes + 0) / serialize_ms * 1000 / 1000000) }, { _0: "ratio", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(parse_ms / serialize_ms) }, { _0: "roundtrip", _1: _M0IPC14bool4BoolPC14json6ToJson8to__json(roundtrip) }];
  const out = _M0MPC14json4Json6object(_M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 7), undefined));
  return _M0MPC14json4Json17stringify_2einner(out, false, 0, undefined);
}
function _M0FP312yuxuan_2dfan8moonmark4demo20json__to__toml__text(json) {
  let msg;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark20json__to__toml__text(json);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _toml = _Ok._0;
      return _toml;
    } else {
      const _Err = _bind;
      const _msg = _Err._0;
      msg = _msg;
      break _L;
    }
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo20toml__to__json__text(toml) {
  let msg;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark20toml__to__json__text(toml, 0);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _json = _Ok._0;
      return _json;
    } else {
      const _Err = _bind;
      const _msg = _Err._0;
      msg = _msg;
      break _L;
    }
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo24toml__to__json__text__11(toml) {
  let msg;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark20toml__to__json__text(toml, 1);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _json = _Ok._0;
      return _json;
    } else {
      const _Err = _bind;
      const _msg = _Err._0;
      msg = _msg;
      break _L;
    }
  }
  return `error: ${msg}`;
}
function _M0FP312yuxuan_2dfan8moonmark4demo19render__html__extra(md) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(md, _M0FP212yuxuan_2dfan8moonmark14extra__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo18stats__json__extra(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark14extra__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo18render__html__math(md) {
  return _M0FP212yuxuan_2dfan8moonmark21render__with__options(md, _M0FP212yuxuan_2dfan8moonmark13math__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__math(md) {
  return _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__with(md, _M0FP212yuxuan_2dfan8moonmark13math__options());
}
function _M0FP312yuxuan_2dfan8moonmark4demo4hex4(n) {
  const digits = "0123456789abcdef";
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(3);
  while (true) {
    if (i.val >= 0) {
      const d = n >> (Math.imul(i.val, 4) | 0) & 15;
      _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(_M0MPC16string6String9to__array(digits), d));
      i.val = i.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(s) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = _M0MPC16string6String9to__array(s);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      const _bind$4 = c;
      switch (_bind$4) {
        case 34: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\\"");
          break;
        }
        case 92: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\\\");
          break;
        }
        case 10: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\n");
          break;
        }
        case 13: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\r");
          break;
        }
        case 9: {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "\\t");
          break;
        }
        default: {
          if (c < 32) {
            _M0IPB13StringBuilderPB6Logger13write__string(sb, `\\u${_M0FP312yuxuan_2dfan8moonmark4demo4hex4(c)}`);
          } else {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP312yuxuan_2dfan8moonmark4demo15doc__site__json() {
  const config = new _M0TP212yuxuan_2dfan8moonmark13DocSiteConfig("moonmark 文档站示例", "", true, false, true, false, true);
  const pages = new _M0TPB5ArrayGRP212yuxuan_2dfan8moonmark7DocPageE([new _M0TP212yuxuan_2dfan8moonmark7DocPage("intro", "入门", 1, "# 介绍\n\nmoonmark 是用 MoonBit 写的 CommonMark 解析器。\n\n## 它能做什么\n\n- 解析 Markdown，输出 HTML\n- 生成文档站、博客、幻灯片\n"), new _M0TP212yuxuan_2dfan8moonmark7DocPage("api", "参考", 1, "# API\n\n`render` 是最常用的入口。\n\n| 函数 | 用途 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n"), new _M0TP212yuxuan_2dfan8moonmark7DocPage("extensions", "参考", 2, "# 扩展语法\n\n定义列表\n:   术语加一行 `: 定义`，渲染为 `<dl>`。\n\n二次方\n:   `x^2^` 是上标。\n")], 3);
  const files = _M0FP212yuxuan_2dfan8moonmark19generate__doc__site(pages, config);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "{\"files\":[");
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = files.len;
  const _bind$2 = files.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let path;
      let content;
      _L: {
        const _path = _foreach_element._0;
        const _content = _foreach_element._1;
        path = _path;
        content = _content;
        break _L;
      }
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, ",");
      }
      first.val = false;
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `{\"path\":\"${_M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(path)}\",\"content\":\"${_M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(content)}\"}`);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "]}");
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP312yuxuan_2dfan8moonmark4demo23split__at__blank__lines(md) {
  const lines = _M0FP212yuxuan_2dfan8moonmark12split__lines(md);
  const chunks = new _M0TPB5ArrayGsE([], 0);
  const cur = new _M0TPB8MutLocalGRPB13StringBuilderE(_M0MPB13StringBuilder21StringBuilder_2einner(8));
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const line = _bind$2[_];
      _M0IPB13StringBuilderPB6Logger13write__string(cur.val, _M0FP212yuxuan_2dfan8moonmark17chars__to__string(line));
      _M0IPB13StringBuilderPB6Logger13write__string(cur.val, "\n");
      if (_M0FP212yuxuan_2dfan8moonmark15is__blank__line(line)) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(chunks, _M0MPB13StringBuilder10to__string(cur.val));
        cur.val = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const rest = _M0MPB13StringBuilder10to__string(cur.val);
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(rest, "")) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(chunks, rest);
  }
  return chunks;
}
function _M0FP312yuxuan_2dfan8moonmark4demo18stream__demo__json(md) {
  const opts = _M0FP212yuxuan_2dfan8moonmark12gfm__options();
  const s = _M0FP212yuxuan_2dfan8moonmark11stream__new(opts);
  const chunks = new _M0TPB5ArrayGsE([], 0);
  const _bind = _M0FP312yuxuan_2dfan8moonmark4demo23split__at__blank__lines(md);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const chunk = _bind$3[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP212yuxuan_2dfan8moonmark5BlockEE(chunks, _M0FP212yuxuan_2dfan8moonmark12stream__feed(s, chunk));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const finish = _M0FP212yuxuan_2dfan8moonmark14stream__finish(s);
  const whole = _M0FP212yuxuan_2dfan8moonmark21render__with__options(md, opts);
  const joined = new _M0TPB8MutLocalGsE("");
  const _bind$4 = chunks.len;
  const _bind$5 = chunks.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const html = _bind$5[_];
      joined.val = `${joined.val}${html}`;
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  joined.val = `${joined.val}${finish}`;
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "{\"chunks\":[");
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGUiiEE(chunks)) {
      if (i.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, ",");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, `\"${_M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(_M0MPC15array5Array2atGUiiEE(chunks, i.val))}\"`);
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, `],\"finish\":\"${_M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(finish)}\",\"whole\":\"${_M0FP312yuxuan_2dfan8moonmark4demo17json__escape__str(whole)}\",\"equal\":${joined.val === whole ? "true" : "false"}}`);
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP312yuxuan_2dfan8moonmark4demo10diff__json(a, b) {
  const opts = _M0FP212yuxuan_2dfan8moonmark12gfm__options();
  const report = _M0FP212yuxuan_2dfan8moonmark27diff__report__with__options(a, b, opts);
  const html = _M0FP212yuxuan_2dfan8moonmark25diff__html__with__options(a, b, opts);
  let unchanged;
  let added;
  let removed;
  let changed;
  _L: {
    const _bind = _M0FP212yuxuan_2dfan8moonmark12diff__counts(_M0FP212yuxuan_2dfan8moonmark30diff__documents__with__options(a, b, opts));
    const _added = _bind._0;
    const _removed = _bind._1;
    const _unchanged = _bind._2;
    const _changed = _bind._3;
    unchanged = _unchanged;
    added = _added;
    removed = _removed;
    changed = _changed;
    break _L;
  }
  const _bind = [{ _0: "report", _1: _M0IPC16string6StringPC14json6ToJson8to__json(report) }, { _0: "html", _1: _M0IPC16string6StringPC14json6ToJson8to__json(html) }, { _0: "added", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(added + 0) }, { _0: "removed", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(removed + 0) }, { _0: "unchanged", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(unchanged + 0) }, { _0: "changed", _1: _M0IPC16double6DoublePC14json6ToJson8to__json(changed + 0) }];
  const out = _M0MPC14json4Json6object(_M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 6), undefined));
  return _M0MPC14json4Json17stringify_2einner(out, false, 0, undefined);
}
export { _M0FP312yuxuan_2dfan8moonmark4demo12render__html as moonmark_render, _M0FP312yuxuan_2dfan8moonmark4demo17render__html__gfm as moonmark_render_gfm, _M0FP312yuxuan_2dfan8moonmark4demo11stats__json as moonmark_stats, _M0FP312yuxuan_2dfan8moonmark4demo16stats__json__gfm as moonmark_stats_gfm, _M0FP312yuxuan_2dfan8moonmark4demo16render__html__hl as moonmark_render_hl, _M0FP312yuxuan_2dfan8moonmark4demo21render__html__gfm__hl as moonmark_render_gfm_hl, _M0FP312yuxuan_2dfan8moonmark4demo15stats__json__hl as moonmark_stats_hl, _M0FP312yuxuan_2dfan8moonmark4demo20stats__json__gfm__hl as moonmark_stats_gfm_hl, _M0FP312yuxuan_2dfan8moonmark4demo18lint__report__json as moonmark_lint, _M0FP312yuxuan_2dfan8moonmark4demo13toc__markdown as moonmark_toc, _M0FP312yuxuan_2dfan8moonmark4demo21analyze__report__text as moonmark_analyze, _M0FP312yuxuan_2dfan8moonmark4demo17toml__parse__json as moonmark_toml_parse, _M0FP312yuxuan_2dfan8moonmark4demo21toml__parse__json__11 as moonmark_toml_parse_11, _M0FP312yuxuan_2dfan8moonmark4demo21toml__serialize__text as moonmark_toml_serialize, _M0FP312yuxuan_2dfan8moonmark4demo25toml__serialize__text__11 as moonmark_toml_serialize_11, _M0FP312yuxuan_2dfan8moonmark4demo17json__parse__text as moonmark_json_parse, _M0FP312yuxuan_2dfan8moonmark4demo17json__bench__json as moonmark_json_bench, _M0FP312yuxuan_2dfan8moonmark4demo20json__to__toml__text as moonmark_json_to_toml, _M0FP312yuxuan_2dfan8moonmark4demo20toml__to__json__text as moonmark_toml_to_json, _M0FP312yuxuan_2dfan8moonmark4demo24toml__to__json__text__11 as moonmark_toml_to_json_11, _M0FP312yuxuan_2dfan8moonmark4demo19render__html__extra as moonmark_render_extra, _M0FP312yuxuan_2dfan8moonmark4demo18stats__json__extra as moonmark_stats_extra, _M0FP312yuxuan_2dfan8moonmark4demo18render__html__math as moonmark_render_math, _M0FP312yuxuan_2dfan8moonmark4demo17stats__json__math as moonmark_stats_math, _M0FP312yuxuan_2dfan8moonmark4demo15doc__site__json as moonmark_doc_site, _M0FP312yuxuan_2dfan8moonmark4demo18stream__demo__json as moonmark_stream_demo, _M0FP312yuxuan_2dfan8moonmark4demo10diff__json as moonmark_diff }
//# sourceMappingURL=demo.js.map
