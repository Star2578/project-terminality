# cmd_help.gd
class_name CmdHelp extends BaseCommand

func _init():
	name        = "help"
	description = "List available commands"
	usage       = "help [command] [page]"
	help_text   = """Show all available commands, or detailed info about a specific one.

  help           — list all commands (page 1)
  help 2         — go to page 2
  help [command] — show detailed info about that command"""


func execute(args: Array[String], terminal: Terminal) -> void:
	# HELP [command] — detailed view
	if args.size() > 0 and not args[0].is_valid_int():
		_show_command_detail(args[0].to_lower(), terminal)
		return

	# HELP [page] — paginated list
	var page = 0
	if args.size() > 0 and args[0].is_valid_int():
		page = int(args[0]) - 1  # player types 1-indexed

	var total_pages = CommandRegistry.get_help_page_count()
	page = clampi(page, 0, maxi(total_pages - 1, 0))

	var commands = CommandRegistry.get_help_page(page)

	var output = "─── Available Commands ─── (page %d / %d)\n\n" % [page + 1, total_pages]
	for cmd in commands:
		# Pad command name to 12 chars for clean alignment
		var padded = cmd.name.lpad(12)
		output += "  %s  —  %s\n" % [padded, cmd.description]

	if total_pages > 1:
		output += "\n  Type  help [page]  to navigate   e.g.  help 2"

	terminal.print_output(output, Color.CYAN)


func _show_command_detail(cmd_name: String, terminal: Terminal) -> void:
	var cmd = CommandRegistry.get_command(cmd_name)
	if cmd == null or not cmd.unlocked:
		terminal.print_output("No command named '%s'." % cmd_name, Color.RED)
		return

	var output = "─── %s ───\n\n" % cmd.name.to_upper()
	output += "  %s\n\n" % cmd.description
	output += "  Usage:  %s\n" % cmd.usage
	if cmd.help_text != "":
		output += "\n%s" % cmd.help_text

	terminal.print_output(output, Color.CYAN)
