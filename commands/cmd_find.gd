# cmd_find.gd
class_name CmdFind extends BaseCommand

func _init():
	name        = "find"
	description = "Search for files by name or extension"
	usage       = "find [query]"
	help_text   = """Search the filesystem for files matching a name or pattern.

  find .mem       — find all .mem (memory fragment) files
  find letter     — find any file with 'letter' in its name
  find logs/      — list everything inside the logs directory recursively

Locked files will appear in results but cannot be read without decryption."""
	unlocked    = false


func execute(args: Array[String], terminal: Terminal) -> void:
	if args.is_empty():
		terminal.print_output("Usage: find [query]", Color.RED)
		return

	var query = args[0].to_lower()
	var results = VirtualFilesystem.search(query)

	if results.is_empty():
		terminal.print_output("find: no results for '%s'" % query, Color.CYAN)
		return

	var output = "─── Search: '%s' ─── (%d result(s))\n\n" % [query, results.size()]
	for path in results:
		var node = VirtualFilesystem.get_node_at(path)
		var lock_mark = "  [LOCKED]" if node and node.locked else ""
		output += "  %s%s\n" % [path, lock_mark]

	terminal.print_output(output, Color.GREEN)
