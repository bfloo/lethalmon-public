ya = Yuki::Animation
# Wrap — the target sprite is squeezed in jolts as the coils tighten (5 frames of 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [3, 0.15], [4, 0.15], [3, 0.15],
               [4, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# Target squeezed horizontally on each tightening pulse.
parallel_to_frames = ya.player(ya.wait(0.45), ya.compress(0.2, :target, -0.16, 0.12, iteration: 4))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/wrap', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.5, 0.5),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/wrap'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:wrap, :first_use, animation_user, animation_target)
