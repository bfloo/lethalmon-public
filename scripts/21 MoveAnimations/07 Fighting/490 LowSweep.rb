ya = Yuki::Animation
# Low Sweep — a low kick that knocks the target flat, sprite-sheet driven, plus the user's
# lunge and a Stomp-style flattening of the target.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.1], [6, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
parallel_to_frames = ya.player(ya.wait(0.15), ya.compress(0.25, :target, 0.15, -0.4))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/low_sweep', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/low_sweep'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:low_sweep, :first_use, animation_user, animation_target)
