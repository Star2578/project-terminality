# terminal.gd
# Thin orchestrator. Handles UI only.
# All command logic lives in commands/. All lore lives in virtual_filesystem.gd.
extends Control
class_name Terminal

@onready var text_log_scene: PackedScene            = preload("res://scenes/text_log.tscn")
@onready var text_command_line_scene: PackedScene   = preload("res://scenes/text_command_line.tscn")
@onready var scroll_container: ScrollContainer      = %ScrollContainer
@onready var cmd_container: VBoxContainer           = %CmdContainer

var command_history: Array[String] = []
var history_index: int             = -1
var current_command_line: Control  = null


func _ready():
	_print_boot_sequence()
	add_command_line()


## ─── Boot ────────────────────────────────────────────────────────────────────

func _print_boot_sequence():
	print_output(r"""SYNAPSE/OS  v4.2.1  [Build 2094.03.11-STABLE]
NeuroCorp Systems Division — Cognitive Interface Platform
  _____                   _             _ _ _           
 |_   _|__ _ __ _ __ ___ (_)_ __   __ _| (_) |_ _   _ 
   | |/ _ \ '__| '_ ` _ \| | '_ \ / _` | | | __| | | |
   | |  __/ |  | | | | | | | | | | (_| | | | |_| |_| |
   |_|\___|_|  |_| |_| |_|_|_| |_|\__,_|_|_|\__|\__, |
                                                |___/

Copyright (c) 2051-2094 NeuroCorp Amalgamated Ltd.
All rights reserved. Unauthorized neural access is a Class-I felony.

──────────────────────────────────────────────────────
 Initializing Cortex Bridge Protocol...............OK
 Loading memory partition index....................OK
 Verifying identity matrix.........................WARN
 Checking integrity of long-term memory............FAIL
 Recovering session from last checkpoint...........OK
──────────────────────────────────────────────────────

WARNING: Long-term memory partition corrupted or missing.
         Some files and logs may be inaccessible.
         Contact your assigned NeuroCorp technician.
         Case ID: #NC-7734-VALE

Estimated cognitive load: 12%% of baseline
Session host: WARD-7 // BED-03 // PATIENT TERMINAL
""")
	print_output("Type  HELP  for a list of available commands.", Color.CYAN)


## ─── UI ──────────────────────────────────────────────────────────────────────

func scroll_to_bottom():
	await get_tree().process_frame
	scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)


func add_command_line():
	var cmd_line = text_command_line_scene.instantiate()
	cmd_container.add_child(cmd_line)
	current_command_line = cmd_line

	cmd_line.command_submitted.connect(_on_command_submitted)
	cmd_line.history_up.connect(_on_history_up)
	cmd_line.history_down.connect(_on_history_down)

	cmd_line.focus_input()
	await scroll_to_bottom()


## Prints a line of output above the current command line.
func print_output(text: String, color: Color = Color.GREEN):
	var log_entry: TextLog = text_log_scene.instantiate()
	cmd_container.add_child(log_entry)
	cmd_container.move_child(log_entry, cmd_container.get_child_count() - 2)
	log_entry.set_text_log(text, color)
	await scroll_to_bottom()


## Removes all output entries but keeps the active command line.
func clear_log():
	for child in cmd_container.get_children():
		if child != current_command_line:
			child.queue_free()


## ─── Command Handling ────────────────────────────────────────────────────────

func _on_command_submitted(command: String):
	var trimmed = command.strip_edges()
	if trimmed == "":
		return

	command_history.push_front(trimmed)
	history_index = -1

	if current_command_line:
		current_command_line.lock()

	_process_command(trimmed)
	add_command_line()


func _process_command(command: String):
	var parts  = command.split(" ", false)
	var cmd    = parts[0].to_lower()
	var args   = parts.slice(1)

	# Delegate everything to the registry — terminal never grows
	var found = CommandRegistry.execute(cmd, args, self)
	if not found:
		print_output(
			"Unknown command: '%s'\nType  HELP  for a list of available commands." % cmd,
			Color.RED
		)


## ─── History Navigation ───────────────────────────────────────────────────────

func _on_history_up():
	if command_history.is_empty() or current_command_line == null:
		return
	history_index = mini(history_index + 1, command_history.size() - 1)
	current_command_line.set_input_text(command_history[history_index])


func _on_history_down():
	if current_command_line == null:
		return
	history_index = maxi(history_index - 1, -1)
	var text = command_history[history_index] if history_index >= 0 else ""
	current_command_line.set_input_text(text)
