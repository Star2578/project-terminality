# cmd_whoami.gd
# Unlocked: false by default. Unlock via CommandRegistry.unlock("whoami")
# when the player finds their patient file or a story trigger fires.
class_name CmdWhoami extends BaseCommand

func _init():
	name        = "whoami"
	description = "Display current session identity"
	usage       = "whoami"
	help_text   = "Queries the identity matrix bound to this cognitive session.\nPartial data may be returned if the memory partition is corrupted."
	unlocked    = false


func execute(args: Array[String], terminal: Terminal) -> void:
	var output = """─── Identity Query ───

  Patient ID  :  VALE-7734
  Full Name   :  [CORRUPTED]
  DOB         :  [CORRUPTED]
  Upload Date :  2094.03.11
  Ward        :  7 / Bed 03
  Status      :  Cognitive session active
  Body Status :  See attending physician — access restricted

  NOTE: Long-term memory partition integrity: 12%%
		Contact NeuroCorp support — Case #NC-7734-VALE"""

	terminal.print_output(output, Color.GREEN)
