ya = Yuki::Animation
# Grass Knot — grass ties itself around the target's legs, tripping it (7 frames of 208x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.065], [1, 0.065], [2, 0.065], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }
# The target trips and crashes down as the knot closes (frames 3-4).
parallel_to_frames = ya.player(ya.wait(0.25), ya.compress(0.25, :target, 0.15, -0.4))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/grass_knot', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/grass_knot'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:grass_knot, :first_use, animation_user, animation_target)
