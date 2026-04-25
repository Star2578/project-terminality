# command_registry.gd
# Autoload singleton. Add as "CommandRegistry" in Project > Project Settings > Autoload.
# Owns all command instances. Terminal delegates all command execution here.
extends Node

## Emitted when a command is unlocked, so UI or other systems can react.
signal command_unlocked(command_name: String)

## Internal map of command name -> BaseCommand instance
var _commands: Dictionary = {}

## Page size for HELP pagination
const HELP_PAGE_SIZE: int = 6


func _ready():
	_register_all_commands()


## ─── Registration ────────────────────────────────────────────────────────────

func _register_all_commands():
	# Add every command instance here.
	# To add a new command: instantiate it and call _register().
	# Nothing else in the codebase needs to change.
	_register(CmdHelp.new())
	_register(CmdClear.new())
	_register(CmdEcho.new())
	_register(CmdHistory.new())
	_register(CmdWhoami.new())
	_register(CmdLs.new())
	_register(CmdRead.new())
	_register(CmdFind.new())
	_register(CmdPing.new())
	_register(CmdDecrypt.new())


func _register(cmd: BaseCommand):
	_commands[cmd.name] = cmd


## ─── Execution ───────────────────────────────────────────────────────────────

## Called by terminal. Returns false if command not found or locked.
func execute(cmd_name: String, args: Array[String], terminal: Terminal) -> bool:
	var cmd: BaseCommand = _commands.get(cmd_name, null)
	if cmd == null or not cmd.unlocked:
		return false
	cmd.execute(args, terminal)
	return true


## ─── Unlocking ───────────────────────────────────────────────────────────────

## Call this from anywhere (story events, reading a file, etc.) to unlock a command.
func unlock(cmd_name: String) -> void:
	if _commands.has(cmd_name):
		_commands[cmd_name].unlocked = true
		command_unlocked.emit(cmd_name)


func lock(cmd_name: String) -> void:
	if _commands.has(cmd_name):
		_commands[cmd_name].unlocked = false


## ─── Queries ─────────────────────────────────────────────────────────────────

## Returns all currently unlocked commands, sorted alphabetically.
func get_unlocked_commands() -> Array[BaseCommand]:
	var result: Array[BaseCommand] = []
	for cmd in _commands.values():
		if cmd.unlocked:
			result.append(cmd)
	result.sort_custom(func(a, b): return a.name < b.name)
	return result


func get_command(cmd_name: String) -> BaseCommand:
	return _commands.get(cmd_name, null)


## Returns how many HELP pages exist given current unlocked commands.
func get_help_page_count() -> int:
	var count = get_unlocked_commands().size()
	return ceili(float(count) / float(HELP_PAGE_SIZE))


## Returns one page of unlocked commands (0-indexed).
func get_help_page(page: int) -> Array[BaseCommand]:
	var all = get_unlocked_commands()
	var start = page * HELP_PAGE_SIZE
	var end = mini(start + HELP_PAGE_SIZE, all.size())
	return all.slice(start, end)