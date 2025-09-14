extends CodeEdit

func _ready() -> void:
	apply_python_highlighting()

func apply_python_highlighting() -> void:
	var hl := CodeHighlighter.new()

	var col_comment = Color.hex(0x6a9955ff)
	var col_string  = Color.hex(0xce9178ff)
	var col_number  = Color.hex(0xb5cea8ff)
	var col_symbol  = Color.hex(0xd4d4d4ff)
	var col_kw      = Color.hex(0xc586c0ff)
	var col_fn      = Color.hex(0x4fc1ffff)
	var col_member  = Color.hex(0x9cdcfeff)

	# Comments (single-line)
	hl.add_color_region("#", "", col_comment, true)

	# Numbers & symbols — FIXED multiline if/else
	if hl.has_method("set_number_color"):
		hl.set_number_color(col_number)
	else:
		hl.number_color = col_number

	if hl.has_method("set_symbol_color"):
		hl.set_symbol_color(col_symbol)
	else:
		hl.symbol_color = col_symbol

	# Strings with prefixes
	var prefixes := ["", "r","R","f","F","b","B","fr","Fr","fR","FR","rf","rF","Rf","RF"]
	for pre in prefixes:
		hl.add_color_region(pre + "\"\"\"", "\"\"\"", col_string, false)
		hl.add_color_region(pre + "'''",   "'''",   col_string, false)
		hl.add_color_region(pre + "\"",    "\"",    col_string, true)
		hl.add_color_region(pre + "'",     "'",     col_string, true)

	# Keywords
	for k in [
		"False","None","True","and","as","assert","async","await","break","class","continue","def",
		"del","elif","else","except","finally","for","from","global","if","import","in","is","lambda",
		"nonlocal","not","or","pass","raise","return","try","while","with","yield"
	]:
		hl.add_keyword_color(k, col_kw)

	# Builtins (treat as keywords now that add_function_color is gone)
	for b in [
		"abs","all","any","ascii","bin","bool","bytearray","bytes","callable","chr","classmethod",
		"compile","complex","delattr","dict","dir","divmod","enumerate","eval","exec","filter","float",
		"format","frozenset","getattr","globals","hasattr","hash","help","hex","id","input","int",
		"isinstance","issubclass","iter","len","list","locals","map","max","memoryview","min","next",
		"object","oct","open","ord","pow","print","property","range","repr","reversed","round","set",
		"setattr","slice","sorted","staticmethod","str","sum","super","tuple","type","vars","zip"
	]:
		hl.add_keyword_color(b, col_fn)

	# Member keywords (if available)
	if hl.has_method("add_member_keyword_color"):
		for m in [
			"sys","os","math","time","itertools","functools","pathlib","json","re",
			"typing","dataclasses","subprocess","collections","datetime","asyncio"
		]:
			hl.add_member_keyword_color(m, col_member)

	syntax_highlighter = hl
