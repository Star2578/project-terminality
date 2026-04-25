# cmd_history.gd
class_name CmdHistory extends BaseCommand

func _init():
	name        = "history"
	description = "Show previously entered commands"
	usage       = "history"
	help_text   = "Displays a numbered list of commands entered this session, most recent first.\nUse the UP / DOWN arrow keys to cycle through history in the input line."


func execute(args: Array[String], terminal: Terminal) -> void:
	if terminal.command_history.is_empty():
		terminal.print_output("No command history yet.", Color.CYAN)
		return

	var output = "─── Command History ───\n\n"
	for i in terminal.command_history.size():
		output += "  %3d  %s\n" % [i + 1, terminal.command_history[i]]

	terminal.print_output(output, Color.CYAN)
