extends SceneTree
func _init() -> void:
	for d in ["res://data/human/tex/", "res://data/bb/"]:
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".wtx") or FileAccess.file_exists(d + f.get_basename() + ".astc.bin"): continue
			var im := Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes(d + f))
			if im.get_width() < 1024: continue
			im.generate_mipmaps(); var w := im.get_width(); var h := im.get_height(); var e := im.compress(Image.COMPRESS_ASTC, Image.COMPRESS_SOURCE_SRGB, Image.ASTC_FORMAT_8x8 if w >= 2048 else Image.ASTC_FORMAT_4x4)
			if e != OK: print("FEHLER ", f, " ", e); continue
			var r := im.get_data(); var o := FileAccess.open(d + f.get_basename() + ".astc.bin", FileAccess.WRITE); o.store_32(w); o.store_32(h); o.store_32(im.get_format()); o.store_32(r.size()); o.store_buffer(r.compress(FileAccess.COMPRESSION_ZSTD))
	print("fertig"); quit()
