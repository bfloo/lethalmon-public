ya = Yuki::Animation
# Low Kick — low sweep on the target plus the user's lunge and a target shake (4 frames, 104x192).
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.1], [3, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# Shake must fit inside the remaining frame duration, otherwise the sheet's last frame would
# stay on screen after the frames finish while the shake plays out.
parallel_to_frames = ya.player(ya.wait(0.15), ya.sprite_shake(0.2, :target, 7, 3))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/low_kick', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/low_kick'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:low_kick, :first_use, animation_user, animation_target)
