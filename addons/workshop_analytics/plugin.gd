@tool
extends EditorPlugin
var exporter: EditorExportPlugin
func _enter_tree() -> void:
 exporter=AnalyticsExport.new()
 add_export_plugin(exporter)
func _exit_tree() -> void:
 remove_export_plugin(exporter)
class AnalyticsExport extends EditorExportPlugin:
 func _get_name() -> String: return "WorkshopAnalytics"
 func _supports_platform(platform: EditorExportPlatform) -> bool: return platform is EditorExportPlatformAndroid
 func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
  var path="res://addons/workshop_analytics/bin/workshop-analytics.aar"
  return PackedStringArray([path]) if FileAccess.file_exists(path) else PackedStringArray()
 func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
  return PackedStringArray(["com.google.firebase:firebase-analytics:22.4.0"]) if FileAccess.file_exists("res://addons/workshop_analytics/bin/workshop-analytics.aar") else PackedStringArray()
