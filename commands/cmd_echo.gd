# cmd_echo.gd
class_name CmdEcho extends BaseCommand

func _init():
	name        = "echo"
	description = "Print text back to the terminal"
	usage       = "echo [text]"
	help_text   = "Repeats whatever you type after the command.\n\n  Example:  echo hello world"


func execute(args: Array[String], terminal: Terminal) -> void:
	if args.is_empty():
		terminal.print_output("")
		return
	terminal.print_output(" ".join(args))
