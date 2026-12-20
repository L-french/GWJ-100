extends Node2D

@onready var noise_sprite_1: Sprite2D = %NoiseSprite1
@onready var noise_sprite_2: Sprite2D = %NoiseSprite2
@onready var speech_sprite: Sprite2D = %SpeechSprite


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	while true:
		await get_tree().create_timer(randf_range(0.2, 2.0)).timeout

		if randf() < 0.7:
			var pound_delay := randf_range(0.2, 0.5)
			var noise_sprite := noise_sprite_1 if randf() < 0.5 else noise_sprite_2
			for i in range(randi_range(2, 3)):
				AudioBus.pound_player.play()
				noise_sprite.self_modulate.a = 1.0
				var tween := noise_sprite.create_tween()
				tween.tween_property(noise_sprite, "self_modulate:a", 0.0, 0.19)

				await get_tree().create_timer(pound_delay).timeout
		else:
			speech_sprite.visible = true
			await get_tree().create_timer(randf_range(0.5, 1.0)).timeout
			speech_sprite.visible = false
