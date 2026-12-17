ya = Yuki::Animation
# Extrasensory — extrasensory power radiating from the user (3 frames of 104x192).
# The target's sprite ripples under the psychic effect (00 Helpers/003 SpriteWave.rb).
animation_target = ya.player(ya.wait(0.4), ya.sprite_wave(1.3, :target))

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [0, 0.15], [1, 0.15], [2, 0.15], [0, 0.15], [1, 0.15],
               [2, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/extrasensory', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/extrasensory'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:extrasensory, :first_use, animation_user, animation_target)
