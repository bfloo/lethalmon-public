ya = Yuki::Animation
# Coil — the user curls up on itself, its sprite tightening in shudders.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15], [6, 0.15], [7, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# Negative x / positive y compress the user horizontally while stretching it vertically, applied
# to the user itself rather than a target.
parallel_to_frames = ya.player(ya.wait(0.35), ya.compress(0.2, :user, -0.16, 0.12, iteration: 4))

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/coil', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/coil'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:coil, :first_use, animation_user, animation_target)
