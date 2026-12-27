exec(open('fix1_bahn.py').read().split("sub('bahn_a.gd'")[0])
sub('bahn_a.gd',[
("""	var bi := c.node.get_node_or_null("bill") as MultiMeshInstance3D
	if bi and bi.multimesh:
		var b := bi.multimesh.buffer; var treffer := false
""","""	var bs: Array[MultiMeshInstance3D] = []; var bi := c.node.get_node_or_null("bill") as MultiMeshInstance3D
	if bi: bs.append(bi)
	if c.nn:
		for q in c.nn.get_children():
			if bi and q is MultiMeshInstance3D and q.material_override == bi.material_override: bs.append(q)
	for bild in bs:
		if bild.multimesh == null: continue
		var b := bild.multimesh.buffer; var treffer := false
"""),
("if treffer: bi.multimesh.buffer = b","if treffer: bild.multimesh.buffer = b"),
])
