ya = Yuki::Animation
# Chip Away — a hit that ignores stat changes. The lunge is delayed to sync with the audio peak
# at 0.50s (3 frames, 104x192).
animation_user = ya.player(ya.wait(0.325), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.3], [1, 0.12], [2, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/chip_away', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/chip_away'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:chip_away, :first_use, animation_user, animation_target)
