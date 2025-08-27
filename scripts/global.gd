extends Node

var cutscene_playing: bool = false

signal lost  # fire this when the player loses

func start_cutscene():
	cutscene_playing = true

func finish_cutscene():
	cutscene_playing = false
