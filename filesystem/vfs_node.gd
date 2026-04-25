# vfs_node.gd
# A single node (file or directory) in the virtual filesystem.
# Do not instantiate directly — use VfsNode.make_file() or VfsNode.make_dir().
class_name VfsNode

enum Type { FILE, DIRECTORY }

var name: String = ""
var type: Type = Type.FILE

## File content (only meaningful for FILE nodes)
var content: String = ""

## Whether this file requires decryption before reading
var locked: bool = false

## The key that unlocks this file (case-insensitive match in cmd_decrypt)
var unlock_key: String = ""

## Tracks first-read event so VirtualFilesystem can emit a signal once
var has_been_read: bool = false

## Children (only meaningful for DIRECTORY nodes) — key: child name -> VfsNode
var children: Dictionary = {}


static func make_file(p_name: String, p_content: String, p_locked: bool = false, p_key: String = "") -> VfsNode:
	var n = VfsNode.new()
	n.name       = p_name
	n.type       = Type.FILE
	n.content    = p_content
	n.locked     = p_locked
	n.unlock_key = p_key
	return n


static func make_dir(p_name: String) -> VfsNode:
	var n = VfsNode.new()
	n.name = p_name
	n.type = Type.DIRECTORY
	return n


func add_child(node: VfsNode):
	children[node.name] = node


func get_child(child_name: String) -> VfsNode:
	return children.get(child_name, null)