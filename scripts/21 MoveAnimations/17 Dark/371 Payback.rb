ya = Yuki::Animation
# Payback — vengeful energy builds up on the user, then strikes the target.
# Two-phase animation: frames play anchored on :user, then the sprite teleports instantly to
# :target (rescaled) for the ending.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.2], [6, 0.1], [7, 0.2],
                 [8, 0.1], [9, 0.7]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[10, 0.085], [11, 0.085], [12, 0.085], [13, 0.085], [14, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/payback', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.5, 0.5),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/payback'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.5, 0.5),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The lunge starts when the built-up energy teleports onto the target (0.1s initial wait plus
# 1.8s of charging).
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.9), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:payback, :first_use, animation_user, animation_target)
