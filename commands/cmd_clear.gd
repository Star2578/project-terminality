# cmd_clear.gd
class_name CmdClear extends BaseCommand

func _init():
	name        = "clear"
	description = "Clear the terminal screen"
	usage       = "clear"
	help_text   = "Removes all output from the current session view. Does not delete any files or logs."


func execute(args: Array[String], terminal: Terminal):
	terminal.clear_log()
