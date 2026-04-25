# cmd_decrypt.gd
class_name CmdDecrypt extends BaseCommand

func _init():
	
	name        = "decrypt"
	description = "Attempt to unlock an encrypted file"
	usage       = "decrypt [path] [key]"
	help_text   = """Attempt to decrypt a locked file using a key.

  decrypt vault/memory_01 VALE     — try key 'VALE' on the file
  decrypt personal/letter          — attempt keyless decrypt (may fail)

Keys are hidden throughout the system in logs, notes, and memory fragments.
Wrong keys are logged. Too many failed attempts may trigger a lockout."""
	unlocked    = false

var _failed_attempts: Dictionary = {}
const MAX_ATTEMPTS: int = 5


func execute(args: Array[String], terminal: Terminal) -> void:
	if args.is_empty():
		terminal.print_output("Usage: decrypt [path] [key]", Color.RED)
		return

	var path = args[0]
	var key  = args[1].to_upper() if args.size() > 1 else ""

	var node = VirtualFilesystem.get_node_at(path)

	if node == null:
		terminal.print_output("decrypt: '%s': No such file" % path, Color.RED)
		return

	if not node.locked:
		terminal.print_output("decrypt: '%s' is not encrypted. Use  read  to view it." % path, Color.CYAN)
		return

	# Check lockout
	var attempts = _failed_attempts.get(path, 0)
	if attempts >= MAX_ATTEMPTS:
		terminal.print_output(
			"decrypt: '%s': LOCKED OUT — too many failed attempts.\nContact NeuroCorp support." % path,
			Color.RED
		)
		return

	# Validate key
	if node.unlock_key != "" and key == node.unlock_key.to_upper():
		node.locked = false
		_failed_attempts.erase(path)
		VirtualFilesystem.file_decrypted.emit(path)
		terminal.print_output(
			"Decrypting '%s'...\nKey accepted. File unlocked.\n\nUse  read %s  to view contents." % [path, path],
			Color.GREEN
		)
	else:
		_failed_attempts[path] = attempts + 1
		var remaining = MAX_ATTEMPTS - _failed_attempts[path]
		terminal.print_output(
			"decrypt: incorrect key.\n%d attempt(s) remaining before lockout." % remaining,
			Color.RED
		)
