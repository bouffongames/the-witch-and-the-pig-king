extends Node

var loading_resources: Dictionary = {}  # uid -> callback_info
var loaded_resources: Dictionary = {}   # uid -> resource


func _process(_delta: float) -> void:
	# check all pending resources
	for path: String in loading_resources.keys():
		var data: Variant = loading_resources[path]

		# check if resource is ready
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var resource: Resource = ResourceLoader.load_threaded_get(path)
			loaded_resources[path] = resource

			# execute callback
			@warning_ignore("unsafe_cast")
			_call(path, data["callback"] as Callable)
			loading_resources.erase(path)

		elif status == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_INVALID_RESOURCE:
			printerr("Failed to load asset: invalid asset or has not been loaded")
			loading_resources.erase(path)

		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			printerr("Failed to load asset: ", path)
			loading_resources.erase(path)


func load_asset_request(path: String, callback: Callable) -> void:
	if loaded_resources.has(path):
		# immediately call the call back since the asset is already loaded
		_call(path, callback)
		return
	
	# store callback for asset
	loading_resources[path] = {
		"path": path,
		"callback": callback
	}
	# start load request
	ResourceLoader.load_threaded_request(path)


func fetch_resources(path: String) -> Array[String]:
	return _fetch(path, "tres")


func fetch_scenes(path: String) -> Array[String]:
	return _fetch(path, "tscn")


func _fetch(path: String, extension: String) -> Array[String]:
	var assets: Array[String] = []
	var dir: DirAccess = DirAccess.open(path)
	if dir == null: printerr("Could not open folder"); return assets
	dir.list_dir_begin()
	var file_extension: String = "." + extension
	for file: String in dir.get_files():
		var uid: String = ResourceUID.path_to_uid(dir.get_current_dir() + "/" + file)
		if file.ends_with(file_extension):
			assets.append(uid)
		elif file.ends_with(file_extension + ".remap"):
			uid = uid.substr(0, uid.length() - ".remap".length())
			assets.append(uid)
	return assets


func _call(path: String, callback: Callable) -> void:
	var resource: Resource = loaded_resources[path]
	var resource_name: String = resource.resource_path.get_file().trim_suffix("." + resource.resource_path.get_file().get_extension())
	callback.call(resource_name, resource)
