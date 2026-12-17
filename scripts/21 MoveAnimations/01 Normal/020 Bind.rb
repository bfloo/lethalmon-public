ya = Yuki::Animation
# Bind — the target is squeezed in jolts, same treatment as Wrap (3 frames of 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# The target is squeezed HORIZONTALLY on each jolt (a < 0, b > 0). The three 0.24s compressions
# are timed to the three frame-1/frame-2 cycles, after the frame-0 setup.
parallel_to_frames = ya.player(ya.wait(0.12), ya.compress(0.24, :target, -0.16, 0.12, iteration: 3))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/bind', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/bind'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:bind, :first_use, animation_user, animation_target)
