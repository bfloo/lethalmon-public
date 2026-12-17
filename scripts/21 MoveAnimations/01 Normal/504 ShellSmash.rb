ya = Yuki::Animation
# Shell Smash — the shell shatters, and the user flinches at the moment it breaks
# (4 frames, 104x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.18], [1, 0.75], [2, 0.12], [3, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# Small compression timed to the shell breaking (frame 2, at 0.93s into the frame sequence).
parallel_to_frames = ya.player(ya.wait(0.9), ya.compress(0.25, :user, 0.18, -0.3))

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/shell_smash', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/shell_smash'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:shell_smash, :first_use, animation_user, animation_target)
