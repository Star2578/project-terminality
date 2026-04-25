# story_manager.gd
# Autoload singleton. Add as "StoryManager" in Project Settings > Autoload.
#
# This is the ONLY place that decides when commands and files get unlocked.
# Connect to VirtualFilesystem signals and CommandRegistry signals here.
# Keep all progression logic here so it's easy to find and tweak.
extends Node


func _ready():
	# React to file reads
	VirtualFilesystem.file_read.connect(_on_file_read)
	VirtualFilesystem.file_decrypted.connect(_on_file_decrypted)

	# React to commands being unlocked (e.g. to chain unlocks)
	CommandRegistry.command_unlocked.connect(_on_command_unlocked)

	# Apply initial unlock state
	_apply_initial_unlocks()


## ─── Initial State ───────────────────────────────────────────────────────────
## Commands unlocked from the start. Everything else starts locked.

func _apply_initial_unlocks():
	# Available immediately — the basics
	CommandRegistry.unlock("help")
	CommandRegistry.unlock("clear")
	CommandRegistry.unlock("echo")
	CommandRegistry.unlock("history")
	# These start locked — player must earn them:
	# whoami, ls, read, find, ping, decrypt


## ─── File Read Triggers ───────────────────────────────────────────────────────
## Called the FIRST TIME a file is read (not on every read).

func _on_file_read(path: String):
	match path:
		# Reading the system readme unlocks ls and read
		"/system/readme":
			CommandRegistry.unlock("ls")
			CommandRegistry.unlock("read")

		# Reading any log unlocks ping
		"/logs/day_001":
			CommandRegistry.unlock("ping")

		# Reading day_002 log unlocks whoami
		"/logs/day_002":
			CommandRegistry.unlock("whoami")

		# Reading day_003 (corrupted) unlocks find
		"/logs/day_003":
			CommandRegistry.unlock("find")

		# Reading the contacts file hints at decrypt existence
		"/personal/contacts":
			CommandRegistry.unlock("decrypt")

		# Reading all three memory fragments could trigger something...
		"/mem/fragment_03.mem":
			_check_all_fragments_read()


## ─── Decrypt Triggers ────────────────────────────────────────────────────────

func _on_file_decrypted(path: String):
	match path:
		# Unlocking identity reveals the player's real name — big moment
		"/vault/identity":
			pass  # Hook: show a special message, play a sound, etc.

		"/vault/incident_2094":
			pass  # Hook: endgame reveal


## ─── Command Unlock Chains ───────────────────────────────────────────────────

func _on_command_unlocked(command_name: String):
	match command_name:
		"ls":
			# When ls unlocks, also make the system readme readable
			# (it was always there, but now they can navigate to it)
			pass


## ─── Compound Conditions ─────────────────────────────────────────────────────

func _check_all_fragments_read():
	var f1 = VirtualFilesystem.get_node_at("/mem/fragment_01.mem")
	var f2 = VirtualFilesystem.get_node_at("/mem/fragment_02.mem")
	var f3 = VirtualFilesystem.get_node_at("/mem/fragment_03.mem")

	if f1 and f2 and f3 and f1.has_been_read and f2.has_been_read and f3.has_been_read:
		# All three fragments read — unlock the encrypted fragment
		# (This key is hidden in vault/identity which they need to decrypt first)
		pass  # Hook: could unlock a bonus file or trigger a cinematic