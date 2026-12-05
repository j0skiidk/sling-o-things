extends Control

@onready var title = $vBox/title
@export var t_txt : String
var t_pf = "[b][font_size=24]"
@onready var desc = $vBox/desc
@export var d_txt : String
var d_pf = "[i][color=\"a6a6a6ff\"][font_size=16]"
@onready var stats = $vBox/stats
@export var st = []

func _process(_delta: float) -> void:
	var gray = Color("a6a6a6ff")
	if t_txt:
		title.text = t_pf + t_txt
	else:
		title.text = ""

	if d_txt:
		desc.text = d_pf + d_txt
	else:
		desc.text = ""

	if st:
		var renames = {
			"dmg" = "damage",
			"run_mult" = "speed",
			"jump_mult" = "jump height",
			"grav_mult" = "player gravity",
			"time_death" = "idfk",
			"p_size" = "player size",
			"b_size" = "bullet size",
			"gravity" = "ball gravity",
			"amt" = "balls",
			"spread" = "accuracy",
			"time_charge" = "charge time",
		}

		var inv = ["time_charge", "spread", "p_size"]

		var att = []
		var val = []
		var pos = Color("238c4fff")
		var neg = Color("d12f40ff")
		var eq = Color("4971ceff")
		# print(st)
		for i in st:
			if renames.has(i): att.append(renames[i])
			else: att.append(i)
			var v = st[i]["val"]
			var p_col
			var n_col
			if !inv.has(i):
				p_col = pos
				n_col = neg
			else:
				p_col = neg
				n_col = pos
			if v is int or v is float:
				var op = st[i]["op"]

				match op:
					"+":
						if v > 0:
							val.append("  [font_size=20][color=\"" + p_col.to_html() + "\"][b]+[/b][/color][/font_size]")
						else:
							val.append("  [font_size=20][color=\"" + n_col.to_html() + "\"][b]—[/b][/color][/font_size]")
					"*":
						if v >= 1:
							val.append("  [font_size=20][color=\"" + p_col.to_html() + "\"][b]+[/b][/color][/font_size]")
						else:
							val.append("  [font_size=20][color=\"" + n_col.to_html() + "\"][b]—[/b][/color][/font_size]")
					"=":
						val.append("  [font_size=20][color=\"" + eq.to_html() + "\"][b]= " + str(v) + "[/b][/color][/font_size]")
			elif v is bool:
				var op = st[i]["op"]
				match op:
					"!":
						val.append("  [font_size=20][color=\"" + n_col.to_html() + "\"][b]![/b][/color][/font_size]")
					"=":
						var set_v = str(v)[0].to_upper()
						val.append("  [font_size=20][color=\"" + eq.to_html() + "\"][b]= " + set_v + "[/b][/color][/font_size]")

		# print(att)
		# print(val)

		var txt = ""
		for i in range(st.size()):
			if i > 0: txt += "\n"
			txt += "[font_size=18]" + att[i] + "[/font_size]" + val[i]

		stats.text = txt
