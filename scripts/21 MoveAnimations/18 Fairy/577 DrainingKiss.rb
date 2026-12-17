ya = Yuki::Animation
# Draining Kiss — a kiss on the target, then hearts drain back to the user.
# Two-phase animation: frames play anchored on :target, then the sprite teleports instantly to
# :user (rescaled) for the ending.
animation_user = ya.wait(0.1)

frame_waits_1 = [[0, 0.22], [1, 0.18]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[2, 0.15], [3, 0.15], [4, 0.15]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/draining_kiss', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/draining_kiss'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :user),
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:draining_kiss, :first_use, animation_user, animation_target)
