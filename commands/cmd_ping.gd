# cmd_ping.gd
class_name CmdPing extends BaseCommand

func _init():
	name        = "ping"
	description = "Attempt to contact an external address or person"
	usage       = "ping [target]"
	help_text   = """Send a contact signal to a known system or person on the NeuroCorp network.

  ping technician   — attempt to reach your assigned technician
  ping support      — attempt to reach NeuroCorp support
  ping outside      — attempt to reach external network

Response times vary. Some contacts may be offline."""
	unlocked    = false

# Responses keyed by target — easy to expand with new story targets
const RESPONSES: Dictionary = {
	"technician": """PING technician (nc-internal://ward7.tech.local)

  Request sent...
  Request sent...
  Request timeout.

  Last known response: 23 days ago.
  Technician ID: CHEN-0091
  Status: [NO DATA]

  Recommend contacting NeuroCorp support.""",

	"support": """PING support (nc-internal://support.neurocorp.com)

  Connecting...
  Connection established.

  > NEUROCORP AUTOMATED SUPPORT <
  Your case is important to us.
  Average wait time: 14 days.
  Case #NC-7734-VALE has been flagged for review.
  A representative will contact you shortly.

  [This message was generated automatically]""",

	"outside": """PING outside (external)

  Routing request...
  Gateway: BLOCKED

  External network access is disabled for cognitive
  interface patients per NeuroCorp Policy 7.4(b).
  Reason: Memory integrity protection.

  If you believe this is an error, contact support."""
}


func execute(args: Array[String], terminal: Terminal) -> void:
	if args.is_empty():
		terminal.print_output("Usage: ping [target]", Color.RED)
		return

	var target = args[0].to_lower()
	if RESPONSES.has(target):
		terminal.print_output(RESPONSES[target], Color.GREEN)
	else:
		terminal.print_output(
			"PING %s: Host not found.\nUnknown address on NeuroCorp internal network." % target,
			Color.RED
		)
