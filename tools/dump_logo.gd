extends SceneTree
## Dumps the imported logo texture to a PNG master (no GPU needed).

func _initialize() -> void:
	var out := "/tmp/logo_master.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	var tex := load("res://assets/ui/logo_lockup.svg") as Texture2D
	if tex == null:
		print("FAILED to load svg texture")
		quit(1)
		return
	var img := tex.get_image()
	print("IMG ", img.get_size(), " fmt=", img.get_format())
	var err := img.save_png(out)
	print("SAVED ", out, " err=", err)
	quit(0)
