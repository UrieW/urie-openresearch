@tool
extends EditorScript

const REPORTS_DIR := "res://reports"
const OUTPUT_PATH := "res://valid_reports.txt"

func _run() -> void:
	var paths: Array[String] = []
	_scan_dir(REPORTS_DIR, paths)
	paths.sort()
	
	var file := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if not file:
		push_error("Failed to open output file: " + OUTPUT_PATH)
		return
		
	for p in paths:
		file.store_line(p)
	file.close()
	
	EditorInterface.get_resource_filesystem().scan()
	print("Generated %d valid report paths at %s" % [paths.size(), OUTPUT_PATH])

func _scan_dir(dir_path: String, results: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if not dir:
		push_error("Could not open directory: " + dir_path)
		return
		
	dir.list_dir_begin()
	var file_name := dir.get_next()
	
	while file_name != "":
		if not file_name.begins_with("."):
			var full_path := dir_path.path_join(file_name)
			if dir.current_is_dir():
				_scan_dir(full_path, results)
			else:
				var clean_name := full_path.trim_suffix(".remap")
				if clean_name.ends_with(".tres"):
					# Matches ReportData.get_report_id()
					var report_id := clean_name.replace("res://reports/", "").trim_suffix(".tres")
					results.append(report_id)
					
		file_name = dir.get_next()
	dir.list_dir_end()
