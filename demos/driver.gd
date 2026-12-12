# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

extends Node
# Injected by demos/run.jl (via override.cfg) to play each demo headlessly and check that its Julia code ran.
# Prints "GDJL_DEMO_OK" when the checks pass, "GDJL_DEMO_FAILED: ..." otherwise, then quits.

var failures := []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func user_arg(name: String) -> bool:
	return name in OS.get_cmdline_user_args()


func wait_seconds(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var demo: String = ProjectSettings.get_setting("application/config/name")
	if demo.begins_with("Dodge"):
		await dodge()
	elif demo.begins_with("Pong Multiplayer"):
		await multiplayer_pong()
	elif demo.begins_with("Pong"):
		await pong()
	elif demo.begins_with("Squash"):
		await squash()
	elif demo.begins_with("Magical Elf"):
		await magical_elf()
	else:
		failures.append("no driver for " + demo)
	if failures.is_empty():
		print("GDJL_DEMO_OK")
	else:
		print("GDJL_DEMO_FAILED: ", ", ".join(failures))
	get_tree().quit(0 if failures.is_empty() else 1)


func dodge() -> void:
	var main := get_tree().current_scene
	main.call("new_game")
	check(main.get_node("HUD/MessageLabel").text == "Get Ready!", "HUD message after new_game")
	check(main.get_node("Player").visible, "player shown by start")
	await wait_seconds(4.0)
	check(main.get("score") > 0, "score increases")
	check(get_tree().get_nodes_in_group("mobs").size() > 0, "mobs spawned")
	main.call("game_over")
	check(main.get_node("HUD/MessageLabel").text == "Game Over", "game over message")
	await wait_seconds(3.5)
	check(main.get_node("HUD/StartButton").visible, "start button back after the async game-over sequence")


func pong() -> void:
	var ball := get_tree().current_scene.get_node("Ball")
	var start: Vector2 = ball.position
	await wait_seconds(6.0)
	check(ball.position != start, "ball moves")
	check(ball.get("speed") > 100.0, "ball speeds up")
	check(ball.get("direction") != Vector2.LEFT, "ball bounced off a paddle, ceiling or floor")


func squash() -> void:
	var main := get_tree().current_scene
	var before := main.get_child_count()
	await wait_seconds(3.0)
	check(main.get_child_count() > before, "mobs spawned")


func magical_elf() -> void:
	var main := get_tree().current_scene
	var fire: Trail3D = main.get_node("Fireball/Trail")
	var rocket: Trail3D = main.get_node("Rocket/Trail")
	var magic: Trail3D = main.get_node("MagicA/Trail")
	var magic_b: Trail3D = main.get_node("MagicB/Trail")
	var dancer: Node3D = main.get_node("Dancer")
	var start := dancer.position
	var fire_start := fire.global_position
	var rocket_start := rocket.global_position
	var magic_start := magic.global_position
	await wait_seconds(1.0)
	check(dancer.position != start, "elf dances")
	check(fire.global_position != fire_start and rocket.global_position != rocket_start and magic.global_position != magic_start,
			"all spell heads move")
	# Trail3D creates sections on frame_pre_draw, which Godot's headless renderer does not emit.
	var rendered := DisplayServer.get_name() != "headless"
	if OS.get_environment("GDJL_DEMO_RENDERED") == "true":
		check(rendered, "graphical display is available")
	if rendered:
		check(fire.get_current_length() > 0.1, "fireball creates a Trail3D")
		check(rocket.get_current_length() > 0.1, "rocket creates a Trail3D")
		check(magic.get_current_length() > 0.1 and magic_b.get_current_length() > 0.1, "both twirls create a Trail3D")
		var screenshot := OS.get_environment("GDJL_DEMO_SCREENSHOT")
		if not screenshot.is_empty():
			check(get_viewport().get_texture().get_image().save_png(screenshot) == OK, "save screenshot")
	main.get_node("Overlay/Controls/Fire").pressed.emit()
	check(fire.emitting and not rocket.emitting and not magic.emitting and not magic_b.emitting, "fire selection")
	main.get_node("Overlay/Controls/Rocket").pressed.emit()
	check(not fire.emitting and rocket.emitting and not magic.emitting, "rocket selection")
	main.get_node("Overlay/Controls/Magic").pressed.emit()
	check(not fire.emitting and not rocket.emitting and magic.emitting and magic_b.emitting, "magic selection")
	main.get_node("Overlay/Controls/All").pressed.emit()
	check(fire.emitting and rocket.emitting and magic.emitting and magic_b.emitting, "all spells selection")
	main.get_node("Overlay/Controls/Pause").pressed.emit()
	var paused_at := dancer.position
	await wait_seconds(0.2)
	check(dancer.position == paused_at, "pause stops the dance")
	main.get_node("Overlay/Controls/Reset").pressed.emit()
	check(fire.get_current_length() == 0.0, "clear removes trail sections")
	main.get_node("Overlay/Controls/Pause").pressed.emit()
	await wait_seconds(0.2)
	check(dancer.position != paused_at, "resume continues the dance")


func multiplayer_pong() -> void:
	var lobby := get_tree().current_scene.get_node("LobbyPanel")
	if user_arg("host"):
		lobby.call("on_host_pressed")
		check(lobby.get_node("StatusOk").text == "Waiting for player...", "hosting")
	else:
		lobby.get_node("Address").text = "127.0.0.1"
		lobby.call("on_join_pressed")
	# The client process starts a few seconds after the host and needs time to boot Julia.
	for i in 300:
		if get_tree().root.has_node("Pong"):
			break
		await wait_seconds(0.1)
	check(get_tree().root.has_node("Pong"), "game started on both peers")
	if not get_tree().root.has_node("Pong"):
		return
	var ball := get_tree().root.get_node("Pong/Ball")
	var start: Vector2 = ball.position
	# Sampled before the ball can reach a side and be reset to the center.
	await wait_seconds(1.0)
	# When one peer quits, the other's lobby frees the game (as in the original demo).
	check(is_instance_valid(ball) and ball.position != start,
			"ball moves (start %s, now %s, stopped %s, speed %s, processing %s)" % [start,
			ball.position if is_instance_valid(ball) else "freed", ball.get("stopped") if is_instance_valid(ball) else "-",
			ball.get("speed") if is_instance_valid(ball) else "-", ball.is_processing() if is_instance_valid(ball) else "-"])
	if not user_arg("host"):
		await wait_seconds(8.0)   # stay connected until the host has checked its game (it quits first)
