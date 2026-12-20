extends Node

var state := RunState.new()


func new_run():
	state = RunState.new()
	state.clock_start = Time.get_ticks_msec()


class RunState extends Resource:
	var level := 1
	var layout := SafeLayout.new_random()
	var is_escape_possible := false
	var last_safe: SafeDefinition
	var last_manual_page := 0
	var score := 0
	var run_won := false
	var clock_start: int
	var starting_note_read: bool = false


class SafeLayout extends Resource:
	var safes: Array[SafeDefinition]


	static func new_random() -> SafeLayout:
		var layout := SafeLayout.new()

		var goal_safe = SafeDefinition.random_tier3()
		goal_safe.is_goal = true
		goal_safe.note = "Success! You're free to leave."
		goal_safe.treasure += 150
		layout.safes.append(goal_safe)

		var needs_lowtier_note: Array[SafeDefinition] = []

		var hint_safe_1 = SafeDefinition.random_tier3(get_numbers(layout.safes))
		hint_safe_1.note = "The first digit in the secret safe's code is %d." % goal_safe.code[0]
		layout.safes.append(hint_safe_1)
		needs_lowtier_note.append(hint_safe_1)

		var hint_safe_2 = SafeDefinition.random_tier3(get_numbers(layout.safes))
		hint_safe_2.note = "The second digit in the secret safe's code is %d." % goal_safe.code[1]
		layout.safes.append(hint_safe_2)
		needs_lowtier_note.append(hint_safe_2)

		var hint_safe_3 = SafeDefinition.random_tier3(get_numbers(layout.safes))
		hint_safe_3.note = "The secret safe is #%02d." % goal_safe.number
		layout.safes.append(hint_safe_3)
		needs_lowtier_note.append(hint_safe_3)

		for safe in needs_lowtier_note:
			var note_safe = SafeDefinition.random_tier1_or_2(get_numbers(layout.safes))
			note_safe.note = "The code to safe %02d is %d-%d-%d" % [
				safe.number,
				safe.code[0],
				safe.code[1],
				safe.code[2],
			]
			layout.safes.append(note_safe)

		# TODO: Decoys
		for _i in range(25 - layout.safes.size()):
			var trash_safe = SafeDefinition.random_tier1_or_2(get_numbers(layout.safes))
			layout.safes.append(trash_safe)

		layout.safes.shuffle()
		if OS.is_debug_build():
			for safe in layout.safes:
				safe.print_debug_info()

		return layout


	static func get_numbers(safes: Array[SafeDefinition]) -> Array:
		var nums: Array[int] = []
		for safe in safes:
			nums.append(safe.number)
		return nums


class SafeDefinition extends Resource:
	enum Tier {
		ONE,
		TWO,
		THREE,
	}

	var tier: Tier
	var code: Array[int]
	var number: int
	var treasure := 0
	var note := ""
	var is_goal := false
	var is_opened := false


	static func create(tier: Tier, code: Array[int], number: int) -> SafeDefinition:
		var instance = SafeDefinition.new()
		instance.tier = tier
		instance.code = code
		instance.number = number

		match tier:
			Tier.ONE:
				instance.treasure = randi_range(20, 50)
			Tier.TWO:
				instance.treasure = randi_range(60, 80)
			Tier.THREE:
				instance.treasure = randi_range(100, 150)
		return instance


	static func random_tier3(used_numbers: Array[int] = [], sum := 10) -> SafeDefinition:
		var x := randi_range(0, 9)
		var y := randi_range(0, min(9, sum - x))
		var z := sum - x - y
		var num_range = range(0, 100).filter(
			func(x):
				return not used_numbers.has(x),
		)

		var code: Array[int] = [x, y, z]
		return create(Tier.THREE, code, num_range.pick_random())


	static func random_tier2(used_numbers: Array[int] = []) -> SafeDefinition:
		var x := randi_range(0, 9)
		var y := randi_range(0, 9)
		var z := randi_range(0, 9)
		var num_range = range(0, 100).filter(
			func(x):
				return not used_numbers.has(x),
		)

		var code: Array[int] = [x, y, z]
		return create(Tier.TWO, code, num_range.pick_random())


	static func random_tier1(used_numbers: Array[int] = []) -> SafeDefinition:
		var num_range = range(0, 100).filter(
			func(x):
				return not used_numbers.has(x),
		)
		var number = num_range.pick_random()
		var x := 4
		var y: int = number / 10
		var z: int = number % 10

		var code: Array[int] = [x, y, z]
		return create(Tier.ONE, code, number)


	static func random_tier1_or_2(used_numbers: Array[int] = []) -> SafeDefinition:
		if randf() < 0.5:
			return random_tier1(used_numbers)
		else:
			return random_tier2(used_numbers)


	func print_debug_info() -> void:
		print("Safe %02d:" % number)
		print("--------")
		print("Code:     %d%d%d" % [code[0], code[1], code[2]])
		print("Is goal?  %s" % is_goal)
		print("Treasure: %d" % treasure)
		print("Note: \n%s" % note)
		print("")
