class_name Pack
## Liest die komprimierten Datenpakete (JSON-Kopf + Binaer-Abschnitte)
var meta: Dictionary = {}
var _b: PackedByteArray
var _o := 0
static func open(path: String) -> Pack:
	if not FileAccess.file_exists(path): return null
	var f := FileAccess.get_file_as_bytes(path)
	if f.size() < 8: return null
	var p := Pack.new()
	p._b = f.slice(4).decompress(f.decode_u32(0), FileAccess.COMPRESSION_ZSTD)
	var n := p._b.decode_u32(0)
	p.meta = JSON.parse_string(p._b.slice(4, 4 + n).get_string_from_utf8())
	p._o = 4 + n
	return p
func has(k: String) -> bool: return meta["_s"].has(k)
func raw(k: String) -> PackedByteArray:
	if not meta["_s"].has(k): return PackedByteArray()
	var s: Array = meta["_s"][k]
	return _b.slice(_o + int(s[0]), _o + int(s[0]) + int(s[1]))
func f32(k: String) -> PackedFloat32Array: return raw(k).to_float32_array()
func i32(k: String) -> PackedInt32Array: return raw(k).to_int32_array()
func v3(k: String) -> PackedVector3Array: return raw(k).to_vector3_array()
func v2(k: String) -> PackedVector2Array: return raw(k).to_vector2_array()
