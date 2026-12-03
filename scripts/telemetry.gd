extends Node
func event(name: String, parameters: Dictionary = {}) -> void:
 if OS.is_debug_build(): print("EVENT ",name," ",JSON.stringify(parameters))
 if Engine.has_singleton("WorkshopAnalytics") and Progress.data.settings.analytics:
  Engine.get_singleton("WorkshopAnalytics").logEvent(name,JSON.stringify(parameters))
func consent(enabled: bool) -> void:
 Progress.data.settings.analytics=enabled
 Progress.save()
 if Engine.has_singleton("WorkshopAnalytics"):
  Engine.get_singleton("WorkshopAnalytics").setEnabled(enabled)
func _ready() -> void:
 consent(Progress.data.settings.analytics)
