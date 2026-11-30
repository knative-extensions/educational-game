extends SceneTree
# Loads every script and scene of the project, so parse and compile errors
# (including references to the autoload singletons) fail CI.
# Run: godot --headless --path . -s res://ci/check_project.gd

const SKIP_DIRS := ["res://.godot", "res://addons", "res://ci"]

var failures: Array[String] = []

func _initialize() -> void:
	# Autoloads are added on the first frame; check after that.
	process_frame.connect(_check, CONNECT_ONE_SHOT)

func _check() -> void:
	print("autoloads: ConveyerController=%s Level=%s AudioManager=%s" % [
		root.has_node("ConveyerController"), root.has_node("Level"), root.has_node("AudioManager")])
	var files: Array[String] = []
	_collect("res://", files)
	files.sort()
	for path in files:
		var res := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if res == null:
			failures.append(path)
		elif res is GDScript and not (res as GDScript).can_instantiate():
			failures.append(path)
		elif path.get_extension() == "tscn":
			for missing in _missing_ext_resources(path):
				failures.append("%s -> missing %s" % [path, missing])
	print("checked %d files, %d failed" % [files.size(), failures.size()])
	for f in failures:
		printerr("FAILED: " + f)
	quit(1 if failures.size() > 0 else 0)

# A scene that references a deleted or renamed file still loads, with the
# reference dropped, so check every [ext_resource] path exists.
func _missing_ext_resources(scene_path: String) -> Array[String]:
	var missing: Array[String] = []
	var re := RegEx.create_from_string("^\\[ext_resource[^\\]]*\\bpath=\"([^\"]+)\"")
	for line in FileAccess.get_file_as_string(scene_path).split("\n"):
		var m := re.search(line)
		if m and not ResourceLoader.exists(m.get_string(1)):
			missing.append(m.get_string(1))
	return missing

func _collect(dir_path: String, out: Array[String]) -> void:
	if dir_path in SKIP_DIRS:
		return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for sub in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
	for file in dir.get_files():
		if file.get_extension() in ["gd", "tscn"]:
			out.append(dir_path.path_join(file))
