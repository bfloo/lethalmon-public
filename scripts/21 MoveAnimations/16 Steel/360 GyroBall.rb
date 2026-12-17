ya = Yuki::Animation
# Gyro Ball — a spinning metal top hurled at the target, lunging on impact.
# Two-phase animation (:user -> :target): frames play anchored on one sprite, then the sprite
# teleports instantly to the next anchor (rescaled) for the second phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[7, 0.2], [8, 0.075], [9, 0.075], [10, 0.075]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/gyro_ball', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/gyro_ball'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.725), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:gyro_ball, :first_use, animation_user, animation_target)
