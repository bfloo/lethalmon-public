ya = Yuki::Animation
# Spark — the user builds a charge, then lunges into the target on impact.
#
# Two-phase animation (:user -> :target): frames play anchored on the user, then the sprite
# teleports onto the target for the second phase, rescaled onto the new anchor.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.2], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.6]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[4, 0.1], [5, 0.085], [6, 0.12], [7, 0.12]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/spark', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.6, 0.6),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/spark'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.6, 0.6),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts as the impact teleports onto the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.2), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:spark, :first_use, animation_user, animation_target)
