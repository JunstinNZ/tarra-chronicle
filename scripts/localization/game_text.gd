class_name GameText
extends RefCounted

# Presentation only: never translate content keys, node paths or recorded events.
static func text(source: String) -> String:
	return TranslationServer.translate(source)
