class_name Moves
## Alle Techniken: clip, Name, Schaden, Ausdauer, Tempo, Ziel (head/body/leg), Reichweite, Kosten in Punkten, Mindest-Technik
const M := {
	"jab": {"n": "Jab", "c": "jab", "d": 5.0, "s": 3.0, "v": 1.35, "z": "head", "l": "handL", "r": 1.32},
	"cross": {"n": "Cross", "c": "cross", "d": 9.0, "s": 5.0, "v": 1.2, "z": "head", "l": "handR", "r": 1.36},
	"hookL": {"n": "Haken links", "c": "hookL", "d": 10.0, "s": 6.0, "v": 1.15, "z": "head", "l": "handL", "r": 1.12},
	"hookR": {"n": "Haken rechts", "c": "hookR", "d": 11.0, "s": 6.5, "v": 1.1, "z": "head", "l": "handR", "r": 1.14},
	"upperL": {"n": "Aufwärtshaken links", "c": "upperL", "d": 11.0, "s": 7.0, "v": 1.1, "z": "head", "l": "handL", "r": 1.02, "p": 1, "t": 12},
	"upperR": {"n": "Aufwärtshaken rechts", "c": "upperR", "d": 13.0, "s": 7.5, "v": 1.08, "z": "head", "l": "handR", "r": 1.04, "p": 1, "t": 14},
	"bodyL": {"n": "Leberhaken", "c": "hookL", "d": 11.0, "s": 6.5, "v": 1.1, "z": "body", "l": "handL", "r": 1.08, "p": 1, "t": 15},
	"bodyR": {"n": "Körperhaken", "c": "hookR", "d": 10.0, "s": 6.0, "v": 1.1, "z": "body", "l": "handR", "r": 1.1, "p": 1, "t": 13},
	"overhand": {"n": "Overhand (Sprint + vor + rechts)", "c": "cross", "d": 15.0, "s": 8.5, "v": 1.05, "z": "head", "l": "handR", "r": 1.42, "p": 1, "t": 16, "arc": .34, "step": .30},
	"elbow": {"n": "Ellenbogen (ganz nah + seitlich)", "c": "hookR", "d": 15.0, "s": 6.5, "v": 1.3, "z": "head", "l": "elbowR", "r": .98, "p": 2, "t": 22},
	"check": {"n": "Check Hook (zurück + links)", "c": "hookL", "d": 11.0, "s": 6.0, "v": 1.3, "z": "head", "l": "handL", "r": 1.25, "p": 2, "t": 24, "step": -.34},
	"kneeB": {"n": "Knie zum Körper (ganz nah + rechter Kick)", "c": "frontR", "d": 14.0, "s": 8.0, "v": 1.3, "z": "body", "l": "kneeR", "r": 1.05, "p": 2, "t": 24},
	"calf": {"n": "Calf Kick (Ducken + linker Kick)", "c": "lowR", "d": 11.0, "s": 6.5, "v": 1.3, "z": "leg", "l": "footR", "r": 1.45, "p": 1, "t": 18},
	"lowR": {"n": "Low Kick", "c": "lowR", "d": 9.0, "s": 7.0, "v": 1.15, "z": "leg", "l": "footR", "r": 1.42},
	"lowL": {"n": "Low Kick links", "c": "lowL", "d": 8.0, "s": 6.5, "v": 1.15, "z": "leg", "l": "footL", "r": 1.4, "p": 1, "t": 12},
	"frontL": {"n": "Teep (Fronttritt)", "c": "frontL", "d": 8.0, "s": 7.0, "v": 1.2, "z": "body", "l": "footL", "r": 1.62, "p": 1, "t": 14, "push": 1.6},
	"bodyK": {"n": "Körper-Roundkick", "c": "roundR", "d": 14.0, "s": 10.0, "v": 1.1, "z": "body", "l": "footR", "r": 1.5, "p": 1, "t": 18},
	"headL": {"n": "High Kick links", "c": "roundL", "d": 19.0, "s": 13.0, "v": 1.1, "z": "head", "l": "footL", "r": 1.5, "p": 2, "t": 26},
	"headR": {"n": "High Kick rechts", "c": "roundR", "d": 21.0, "s": 14.0, "v": 1.08, "z": "head", "l": "footR", "r": 1.52, "p": 2, "t": 30},
	"side": {"n": "Seitkick", "c": "sideR", "d": 15.0, "s": 11.0, "v": 1.15, "z": "body", "l": "footR", "r": 1.66, "p": 2, "t": 28, "push": 2.2},
	"superman": {"n": "Superman Punch", "c": "cross", "d": 20.0, "s": 15.0, "v": .95, "z": "head", "l": "handR", "r": 2.3, "p": 3, "t": 38, "leap": 2.6},
	"knee": {"n": "Flying Knee", "c": "frontR", "d": 24.0, "s": 18.0, "v": 1.1, "z": "head", "l": "kneeR", "r": 2.0, "p": 3, "t": 46, "leap": 2.8},
	"spinK": {"n": "Spinning Back Kick", "c": "sideR", "d": 25.0, "s": 18.0, "v": 1.0, "z": "body", "l": "footR", "r": 1.7, "p": 4, "t": 55, "spin": 1.0, "push": 3.0},
	"spinF": {"n": "Spinning Backfist", "c": "hookR", "d": 22.0, "s": 15.0, "v": 1.0, "z": "head", "l": "handR", "r": 1.4, "p": 3, "t": 50, "spin": 1.0}}
const X := {"takedown": {"n": "Double-Leg-Takedown", "p": 1, "t": 0, "g": 14}, "sub_rnc": {"n": "Rear Naked Choke", "p": 2, "t": 0, "g": 24}, "sub_arm": {"n": "Armbar", "p": 2, "t": 0, "g": 34}, "counter": {"n": "Konter (Block + Schlag)", "p": 2, "t": 25}, "chin": {"n": "Eisenkinn", "p": 3, "t": 30}, "lungs": {"n": "Zweite Luft", "p": 3, "t": 30}}
static func name_(k: String) -> String: return (M.get(k, X.get(k, {})) as Dictionary).get("n", k)
