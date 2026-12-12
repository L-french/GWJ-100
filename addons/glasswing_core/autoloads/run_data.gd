extends Node

var state := RunState.new()


func new_run():
	state = RunState.new()


class RunState extends Resource:
	var level := 1
