# virtual_filesystem.gd
# Autoload singleton. Add as "VirtualFilesystem" in Project Settings > Autoload.
# Owns the in-memory file tree. Commands (ls, read, find, decrypt) query this.
# To add lore: call _add_file() in _build_filesystem() below.
extends Node

## Emitted when a file is read for the first time — use for story triggers.
signal file_read(path: String)

## Emitted when a file is successfully decrypted — use for story triggers.
signal file_decrypted(path: String)

var _root: VfsNode


func _ready():
	_root = VfsNode.make_dir("/")
	_build_filesystem()


## ─── Filesystem Definition ───────────────────────────────────────────────────
## This is where all lore lives as files. Add new entries freely.
## Format: _add_file("folder/filename", "content", locked, "KEY")

func _build_filesystem():
	# ── Directories ──────────────────────────────────────────────────────
	_mkdir("logs")
	_mkdir("personal")
	_mkdir("vault")
	_mkdir("system")
	_mkdir("mem")          # memory fragments — .mem files

	# ── System files ─────────────────────────────────────────────────────
	_add_file("system/motd", """SYNAPSE/OS  v4.2.1  [Build 2094.03.11-STABLE]
NeuroCorp Systems Division — Cognitive Interface Platform

This terminal session is monitored and logged.
Unauthorized access attempts are reported to NeuroCorp Security.""")

	_add_file("system/readme", """Welcome to SYNAPSE/OS.

You are accessing this terminal through a Cognitive Interface Device (CID).
Your physical body is being maintained in Ward 7, Bed 03.

If you experience disorientation, memory gaps, or identity confusion,
this is expected during early post-upload sessions.

For assistance:  ping support
For your records: whoami
To browse files:  ls [folder]
To read a file:   read [path]""")

	# ── Session Logs ─────────────────────────────────────────────────────
	_add_file("logs/day_001", """SESSION LOG — Day 001 post-upload
Technician: CHEN-0091
Patient: VALE-7734

09:14 — Cognitive interface initialized. Patient is non-responsive.
09:31 — First signs of cortical activity. EEG stable.
10:02 — Patient attempted verbal communication. No audio output (expected).
10:45 — Patient discovered terminal interface. Keyboard input registered.
11:03 — Session suspended. Patient fatigue indicators elevated.

Notes: Memory partition corruption is more extensive than pre-upload scans
       suggested. Long-term episodic memory recovery unlikely without
       external stimulus. Will attempt archive-assisted recall tomorrow.
       
       Patient seems calm. That's something.""")

	_add_file("logs/day_002", """SESSION LOG — Day 002 post-upload
Technician: CHEN-0091
Patient: VALE-7734

08:55 — Session resumed. Patient active at terminal within 4 minutes.
        Faster than yesterday. Good sign.
09:20 — Patient navigating filesystem. Did not require instruction.
        Implicit procedural memory intact despite episodic loss.
10:15 — Patient found personal/ directory. Did not attempt to open vault/.
        Interesting restraint. Or they don't know the folder exists yet.
11:40 — Ran 'ping technician' seventeen times.
        I'm right here. I just can't write back through the interface.
        That's... a design flaw I should raise with engineering.

Notes: Cognitive load improving. Now at ~18% baseline.
       Recommend enabling more filesystem access tomorrow.
       Personal note: this patient is different. I can't explain it yet.""")

	_add_file("logs/day_003", """SESSION LOG — Day 003 post-upload
Technician: CHEN-0091
Patient: VALE-7734

[LOG ENTRY CORRUPTED]
[ATTEMPTING RECOVERY...]
[PARTIAL DATA ONLY]

...patient became agitated around 14:...
...asked questions the system cannot...
...I've flagged the anomaly to...
...do NOT open the vault until...
[END OF RECOVERABLE DATA]""")

	_add_file("logs/day_004", """SESSION LOG — Day 004 post-upload
Technician: [NO DATA]
Patient: VALE-7734

No technician assigned today.
CHEN-0091 has not logged in.
Automated monitoring only.

Patient activity: 6 hours, 43 minutes.
Commands run: 47
Files accessed: 11
Anomalous queries: 3 (flagged)

This log was generated automatically.
NeuroCorp Support has been notified.""")

	# ── Personal Files ────────────────────────────────────────────────────
	_add_file("personal/note_to_self", """I wrote this before the upload.
I don't know if I'll remember writing it.

My name is [see vault/identity].
I chose this. I want you to know that.
Nobody made me do it.

The disease was going to take everything anyway.
At least this way, some part of me continues.
Some part of me gets to keep thinking.

If you're reading this — if *I'm* reading this —
please don't be afraid.

You are still you.
Just... differently located.""")

	_add_file("personal/contacts", """─── Saved Contacts ───

  Mara V.          — [relationship: CORRUPTED]    — last contact: 2094.02.28
  Dr. Osei         — Attending Physician           — do not contact directly
  CHEN-0091        — Assigned Technician           — ping technician
  Lior             — [relationship: CORRUPTED]    — last contact: 2092.11.04

NOTE: External contact is restricted per NeuroCorp Policy 7.4(b).
      To request an exception: ping support (Case #NC-7734-VALE)""")

	_add_file("personal/letter_unsent", """To whoever finds this in my apartment:

The plants need water every three days. The big one by the window — Yusuf,
I named him Yusuf — he needs more. Don't let him dry out.

I'm sorry I didn't say goodbye properly. I didn't know how to explain it.
'I'm uploading my mind into a computer because I'm dying' doesn't
come out right over dinner.

The rent is paid through April. After that, I don't know.
Do whatever you think is right.

I'll still be around. Just... elsewhere.

— V.""")

	# ── Vault (encrypted) ────────────────────────────────────────────────
	_add_file("vault/identity", """─── IDENTITY RECORD — VALE-7734 ───

  Full Name   :  Vesna Alar
  Date of Birth: 2061.07.14
  Occupation  :  Systems Archivist, NeuroCorp Data Division
  Diagnosis   :  Cortikal Atrophy Syndrome, Stage IV
  Upload Auth :  Self-authorized. Signed 2094.03.09.
  
  Pre-upload cognitive baseline: 100%
  Post-upload cognitive load at day 1: 12%
  
  CLASSIFICATION NOTE:
  Subject has Level-3 internal archive access.
  Access was not revoked prior to upload.
  This may be an oversight.
  Or it may not be.""",
	true, "YUSUF")   # Key hidden in the letter

	_add_file("vault/incident_2094", """─── INCIDENT REPORT — INTERNAL — DO NOT DISTRIBUTE ───
  Date: 2094.03.10   (one day before upload)
  Filed by: Director Hale, NeuroCorp Security

  Subject: Pre-upload data exfiltration — VALE-7734 / Vesna Alar
  
  On 2094.03.09, subject accessed archives beyond her authorization level
  using credentials that should have expired in 2093.
  
  Files accessed: [REDACTED]
  Destination of copies: [REDACTED]
  
  Recommendation: Proceed with upload as scheduled.
                  Do not alert subject.
                  Cognitive isolation will prevent further leakage.
                  Monitor terminal activity post-upload.
                  
  Note: Subject is unaware of what she found.
        Keep it that way.""",
	true, "HALE")

	# ── Memory Fragments ─────────────────────────────────────────────────
	_add_file("mem/fragment_01.mem", """[MEMORY FRAGMENT — recovered from corrupted partition]
[Quality: LOW — gaps indicated by ...]

Kitchen. Morning. Someone is making coffee.
The smell of it. Real coffee, not the synthetic kind.
That costs money. Who...

A voice: '...you don't have to do this today...'
My voice: '...I know. I want to.'

Hands on a table. Mine. There's a ring.
I don't have a ring now. Or hands. Or...

[FRAGMENT ENDS]""")

	_add_file("mem/fragment_02.mem", """[MEMORY FRAGMENT — recovered from corrupted partition]
[Quality: MEDIUM]

Server room. Long rows of blinking lights.
I know this place. I worked here.

A colleague — face blurred — slides a drive across a table.
'Don't let them see you look at this.'

I look at it.
I don't remember what I see.

Only that afterwards I went straight to the bathroom
and sat on the floor for a long time.

[FRAGMENT ENDS]""")

	_add_file("mem/fragment_03.mem", """[MEMORY FRAGMENT — recovered from corrupted partition]
[Quality: HIGH — this memory is recent]

A form. NeuroCorp Upload Authorization.
My handwriting on the signature line.
The pen still in my hand.

Dr. Osei across the desk: 'Last chance to change your mind.'

I put the pen down.
I don't change my mind.

What I'm thinking, in that moment:
*At least inside the system, I can keep looking.*

[FRAGMENT ENDS]""", true, "ALAR")


## ─── API ─────────────────────────────────────────────────────────────────────

## Returns the VfsNode at the given path, or null if not found.
## Path can be absolute ("/logs/day_001") or relative ("logs/day_001").
func get_node_at(path: String) -> VfsNode:
	var parts = _split_path(path)
	var current = _root
	for part in parts:
		if current.type != VfsNode.Type.DIRECTORY:
			return null
		current = current.get_child(part)
		if current == null:
			return null
	return current


## Returns direct children of a directory path as an Array[VfsNode].
func get_vfs_children(path: String) -> Array[VfsNode]:
	var node = get_node_at(path)
	if node == null or node.type != VfsNode.Type.DIRECTORY:
		return []
	var result: Array[VfsNode] = []
	for child in node.children.values():
		result.append(child)
	result.sort_custom(func(a, b): return a.name < b.name)
	return result


## Recursive search — returns all paths where name contains query string.
func search(query: String) -> Array[String]:
	var results: Array[String] = []
	_search_recursive(_root, "/", query.to_lower(), results)
	return results


## ─── Helpers ─────────────────────────────────────────────────────────────────

func _mkdir(path: String):
	var parts = _split_path(path)
	var current = _root
	for part in parts:
		var existing = current.get_child(part)
		if existing == null:
			var new_dir = VfsNode.make_dir(part)
			current.add_child(new_dir)
			current = new_dir
		else:
			current = existing


func _add_file(path: String, content: String, locked: bool = false, key: String = ""):
	var parts = _split_path(path)
	var file_name = parts[-1]
	var dir_parts = parts.slice(0, parts.size() - 1)

	# Ensure parent directories exist
	var current = _root
	for part in dir_parts:
		var child = current.get_child(part)
		if child == null:
			var new_dir = VfsNode.make_dir(part)
			current.add_child(new_dir)
			current = new_dir
		else:
			current = child

	current.add_child(VfsNode.make_file(file_name, content, locked, key))


func _split_path(path: String) -> Array[String]:
	var clean = path.strip_edges().trim_prefix("/").trim_suffix("/")
	if clean == "" or clean == "/":
		return []
	var parts: Array[String] = []
	for p in clean.split("/"):
		if p != "":
			parts.append(p)
	return parts


func _search_recursive(node: VfsNode, current_path: String, query: String, results: Array[String]):
	for child_name in node.children:
		var child: VfsNode = node.children[child_name]
		var child_path = (current_path.trim_suffix("/") + "/" + child_name).trim_prefix("//").replace("//", "/")
		if child_name.to_lower().contains(query):
			results.append(child_path)
		if child.type == VfsNode.Type.DIRECTORY:
			_search_recursive(child, child_path, query, results)