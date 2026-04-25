extends RichTextLabel
class_name TextLog


func set_text_log(text_log: String, color: Color = Color.GREEN):
	clear()
	push_color(color)
	add_text(text_log)
	pop()