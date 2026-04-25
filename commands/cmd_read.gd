# cmd_read.gd
class_name CmdRead extends BaseCommand

func _init():
	name        = "read"
	description = "Display the contents of a file"
	usage       = "read [path]"
	help_text   = """Read and display the contents of a file.

  read logs/day_001     — read a session log
  read personal/letter  — read a personal document

Some files may be locked and require decryption first.
Use  ls [folder]  to see available files."""
	unlocked    = false


func execute(args: Array[String], terminal: Terminal) -> void:
	if args.is_empty():
		terminal.print_output("Usage: read [path]", Color.RED)
		return

	var path = args[0]
	var node = VirtualFilesystem.get_node_at(path)

	if node == null:
		terminal.print_output("read: '%s': No such file or directory" % path, Color.RED)
		return

	if node.type == VfsNode.Type.DIRECTORY:
		terminal.print_output("read: '%s' is a directory. Use  ls  to list its contents." % path, Color.RED)
		return

	if node.locked:
		terminal.print_output(
			"read: '%s': Access denied — file is encrypted.\nUse  decrypt [path]  if you have the key." % path,
			Color.RED
		)
		return

	# File is readable — emit unlock event if first read
	if not node.has_been_read:
		node.has_been_read = true
		VirtualFilesystem.file_read.emit(path)

	terminal.print_output(node.content, Color.GREEN)
