extends Control

@export_file("*.py") var script_path := "res://script.py"  # where your Python script lives
@export var output_path := "res://output.txt"  # <-- where to append
@export var problem_bbcode := "[b]Sample Problem[/b]\nWrite code on the right, then click Submit. ddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\nddcvd\n"

# If empty, we’ll pick a likely default per OS. Or set an absolute path if you prefer.
@export var python_executable := ""

@onready var problem_text: RichTextLabel = $HSplitContainer/LeftPane/ProblemText
@onready var code_editor: CodeEdit = $HSplitContainer/RightPane/CodeEditor
@onready var submit_button: Button = $HSplitContainer/RightPane/HBoxContainer/SubmitButton
@onready var output_dialog: AcceptDialog = $OutputDialog
@onready var output_box: TextEdit = $OutputDialog/OutputBox
@onready var LanguageSelect: OptionButton = $HSplitContainer/RightPane/HBoxContainer/CodeLanguageButton
@onready var exit_button: Button = $HSplitContainer/RightPane/HBoxContainer/Button

func _ready() -> void:
	# Initialize left pane content
	problem_text.bbcode_enabled = true
	problem_text.text = ""  # ensure clean, then set bbcode
	problem_text.clear()
	problem_text.append_text("") # avoid warning
	problem_text.parse_bbcode(problem_bbcode)

	# Minimal code editor defaults
	code_editor.placeholder_text = "# Type your code here..."
	#code_editor.show_line_numbers = true

	submit_button.pressed.connect(_on_submit)
	exit_button.pressed.connect(_test_exec)

	# Make output dialog fill nicely
	output_box.editable = false
	output_box.selecting_enabled = true

const TIMEOUT_EXIT_CODE := 124

func _execute_code(script: String, inputf: String, timeout_timelimit: float = 1.0, __child: bool = false, __lines: Array = []) -> Dictionary:
	if __child:
		# child mode: actually run the process and return real result
		var lines := __lines if __lines != null else []
		var args := PackedStringArray([script, inputf])
		print("HERE: ",LanguageSelect.text.to_lower(),PackedStringArray([script, inputf]))
		var exit_code := OS.execute(LanguageSelect.text.to_lower(), PackedStringArray([script, inputf]), lines, true, false)
		print(exit_code, lines)
		return {"exit_code": exit_code, "output": String("\n").join(lines)}

	# parent mode: spawn a thread that calls THIS SAME FUNCTION in child mode
	var th := Thread.new()
	th.start(Callable(self, "_execute_code").bind(script, inputf, timeout_timelimit, true, []))
	
	var t0 := Time.get_ticks_msec()
	while th.is_alive():
		if (Time.get_ticks_msec() - t0) / 1000.0 >= timeout_timelimit:
			# timed out: report and bail (thread/process NOT force-killed)
			return {"exit_code": TIMEOUT_EXIT_CODE, "output": null}
		OS.delay_msec(10) # tiny sleep to avoid busy-wait
		
	# finished before timeout: bubble up child's dictionary
	var result := th.wait_to_finish() as Dictionary
	print(result)
	return result if result.has("exit_code") and result.has("output") else {"exit_code": -1, "output": null}

func _on_submit() -> void:
	# Paths inside your project
	var script := ProjectSettings.globalize_path("res://script.py")
	var inputf := ProjectSettings.globalize_path("res://input.txt")
	
	var f := FileAccess.open(script, FileAccess.WRITE)
	if f == null:
		f = FileAccess.open(script, FileAccess.WRITE)
	if f == null:
		_show_output("Error: couldn't write script to:\n" + script)
		return
	f.store_string(code_editor.text)
	f.flush()
	f.close()

	# Run: python -u script.py input.txt  ( -u = unbuffered so prints show up immediately )
	var result := _execute_code(script, inputf)
	
	# Join lines and show in the popup
	_show_output("[Exit code: %d]\n\n%s" % [result.exit_code, result.output])



func _show_output(text: String) -> void:
	output_box.text = text
	output_dialog.popup_centered_ratio(0.7)

func _test_exec() -> bool:
	# Try `cmd --version` quickly to see if it runs (don’t show a window)
	var script := ProjectSettings.globalize_path("res://script.py")
	var inputf := ProjectSettings.globalize_path("res://input.txt")
	var cmd := "python"
	var out: Array = []
	#var code := OS.execute(cmd, PackedStringArray(["--version"]), out, true, false)
	var code := OS.execute(cmd, PackedStringArray([script]), out, true, false)
	print(out,code)
	return code == 0
