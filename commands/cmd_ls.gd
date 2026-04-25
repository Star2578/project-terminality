# cmd_ls.gd
class_name CmdLs extends BaseCommand

func _init():
	name        = "ls"
	description = "List files and directories at a path"
	usage       = "ls [path]"
	help_text   = """List the contents of a directory in the virtual filesystem.

  ls           — list current directory (root)
  ls logs/     — list contents of the logs folder
  ls personal/ — list contents of the personal folder

Locked files are shown but cannot be read without the correct access."""
	unlocked    = false


func execute(args: Array[String], terminal: Terminal) -> void:
	var path = "/" if args.is_empty() else args[0]
	# Normalize: strip trailing slash unless root
	if path != "/" and path.ends_with("/"):
		path = path.left(path.length() - 1)

	var node = VirtualFilesystem.get_node_at(path)

	if node == null:
		terminal.print_output("ls: cannot access '%s': No such file or directory" % path, Color.RED)
		return

	if node.type == VfsNode.Type.FILE:
		terminal.print_output(node.name, Color.GREEN)
		return

	# It's a directory
	var children = VirtualFilesystem.get_children(path)
	if children.is_empty():
		terminal.print_output("(empty)", Color.DARK_GRAY)
		return

	var output = "─── %s ───\n\n" % path
	for child in children:
		var icon = "DIR " if child.type == VfsNode.Type.DIRECTORY else "FILE"
		var lock_mark = " [LOCKED]" if child.locked else ""
		output += "  [%s]  %s%s\n" % [icon, child.name, lock_mark]

	terminal.print_output(output, Color.GREEN)
