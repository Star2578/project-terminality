# base_command.gd
# Every command extends this. Fill in the 4 properties and override execute().
class_name BaseCommand

## The keyword the player types (lowercase, no spaces)
var name: String = ""

## One-line description shown in HELP list
var description: String = ""

## Usage hint shown in HELP [command], e.g. "echo [text]"
var usage: String = ""

## Extended explanation shown in HELP [command], supports multiple lines
var help_text: String = ""

## Whether this command is visible and usable. Set false to hide until unlocked.
var unlocked: bool = true


## Override this in every command. Return value is unused — use terminal.print_output().
func execute(args: Array[String], terminal: Terminal):
	pass