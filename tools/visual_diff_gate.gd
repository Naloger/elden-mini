extends SceneTree
## Zero-Dependency Godot Visual Regression Diff Gate for EldenMini
## Compares latest Vulkan Visual QA screenshots in .agents/artifacts/visual_qa/
## against golden baselines in .agents/artifacts/visual_qa_baseline/.
##
## Update golden baseline:
##   Godot_v4.7.2-stable_win64_console.exe --headless --path dev -s res://tools/visual_diff_gate.gd -- --update-baseline
## Run regression diff check:
##   Godot_v4.7.2-stable_win64_console.exe --headless --path dev -s res://tools/visual_diff_gate.gd

const MAX_CHANGED_PCT := 3.5      # Fail if > 3.5% of sampled pixels differ meaningfully
const MAX_MAE := 0.030            # Fail if mean absolute RGB delta > 0.030
const PIXEL_DIFF_THRESH := 0.06   # Per-pixel RGB Manhattan delta considered "changed"
const SAMPLE_STRIDE := 2          # Sample every 2nd pixel (640x360 = 230k px) for sub-second speed

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var update_mode := ("--update-baseline" in args)

	var cur_dir := ProjectSettings.globalize_path("res://.agents/artifacts/visual_qa")
	var base_dir := ProjectSettings.globalize_path("res://.agents/artifacts/visual_qa_baseline")
	var diff_dir := ProjectSettings.globalize_path("res://.agents/artifacts/visual_qa_diffs")

	if not DirAccess.dir_exists_absolute(cur_dir):
		printerr("[FAIL] No current Visual QA screenshots found in: ", cur_dir)
		printerr("Run res://tools/capture_visual_qa.gd first.")
		quit(1)
		return

	var pngs: Array[String] = []
	var da := DirAccess.open(cur_dir)
	if da:
		da.list_dir_begin()
		var fn := da.get_next()
		while fn != "":
			if not da.current_is_dir() and fn.ends_with(".png"):
				pngs.append(fn)
			fn = da.get_next()
		da.list_dir_end()
	pngs.sort()

	if pngs.is_empty():
		printerr("[FAIL] No PNG files in ", cur_dir)
		quit(1)
		return

	if update_mode:
		DirAccess.make_dir_recursive_absolute(base_dir)
		var bda := DirAccess.open(base_dir)
		if bda:
			bda.list_dir_begin()
			var bfn := bda.get_next()
			while bfn != "":
				if not bda.current_is_dir() and bfn.ends_with(".png"):
					DirAccess.remove_absolute(base_dir + "/" + bfn)
				bfn = bda.get_next()
			bda.list_dir_end()
		for fn in pngs:
			var img := Image.load_from_file(cur_dir + "/" + fn)
			if img:
				img.save_png(base_dir + "/" + fn)
				print("  [BASELINE UPDATED] ", fn)
		print("=== Updated %d golden baseline images in %s ===" % [pngs.size(), base_dir])
		quit(0)
		return

	if not DirAccess.dir_exists_absolute(base_dir):
		printerr("[FAIL] No golden baseline folder found at: ", base_dir)
		printerr("Initialize it with: --headless --path dev -s res://tools/visual_diff_gate.gd -- --update-baseline")
		quit(1)
		return

	DirAccess.make_dir_recursive_absolute(diff_dir)
	var passed := 0
	var failed := 0

	print("=== ELDENMINI VISUAL REGRESSION DIFF GATE ===")
	for fn in pngs:
		var base_path := base_dir + "/" + fn
		var cur_path := cur_dir + "/" + fn
		if not FileAccess.file_exists(base_path):
			printerr("  [FAIL] Missing baseline for ", fn)
			failed += 1
			continue

		var img_b := Image.load_from_file(base_path)
		var img_c := Image.load_from_file(cur_path)
		if not img_b or not img_c or img_b.get_size() != img_c.get_size():
			printerr("  [FAIL] Image load or size mismatch for ", fn)
			failed += 1
			continue

		var w := img_b.get_width()
		var h := img_b.get_height()
		var total_samples := 0
		var changed_samples := 0
		var sum_abs := 0.0

		for y in range(0, h, SAMPLE_STRIDE):
			for x in range(0, w, SAMPLE_STRIDE):
				var cb := img_b.get_pixel(x, y)
				var cc := img_c.get_pixel(x, y)
				var d := absf(cb.r - cc.r) + absf(cb.g - cc.g) + absf(cb.b - cc.b)
				sum_abs += d / 3.0
				if d > PIXEL_DIFF_THRESH:
					changed_samples += 1
				total_samples += 1

		var mae := sum_abs / maxf(1.0, float(total_samples))
		var changed_pct := (float(changed_samples) / maxf(1.0, float(total_samples))) * 100.0
		var ok := (changed_pct <= MAX_CHANGED_PCT and mae <= MAX_MAE)

		if ok:
			passed += 1
			print("  [PASS] %-20s changed=%.2f%% mae=%.4f" % [fn, changed_pct, mae])
		else:
			failed += 1
			printerr("  [FAIL] %-20s changed=%.2f%% (max %.1f%%) mae=%.4f (max %.3f)" % [fn, changed_pct, MAX_CHANGED_PCT, mae, MAX_MAE])
			# Generate visual diff heatmap PNG for AI / human triage
			var diff_img := Image.create(w, h, false, Image.FORMAT_RGB8)
			for y in range(h):
				for x in range(w):
					var cb := img_b.get_pixel(x, y)
					var cc := img_c.get_pixel(x, y)
					var d := (absf(cb.r - cc.r) + absf(cb.g - cc.g) + absf(cb.b - cc.b)) / 3.0
					if d * 3.0 > PIXEL_DIFF_THRESH:
						diff_img.set_pixel(x, y, Color(clampf(d * 6.0, 0.35, 1.0), 0.08, 0.08))
					else:
						var g := (cc.r + cc.g + cc.b) * 0.16
						diff_img.set_pixel(x, y, Color(g, g, g))
			var out_diff := diff_dir + "/diff_" + fn
			diff_img.save_png(out_diff)
			printerr("         diff heatmap saved -> ", out_diff)

	print("=== VISUAL DIFF SUMMARY: %d PASSED, %d FAILED ===" % [passed, failed])
	quit(0 if failed == 0 else 1)
