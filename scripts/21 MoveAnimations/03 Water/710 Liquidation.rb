ya = Yuki::Animation
# Liquidation — the user gathers water then slams it onto the target, lunging on impact.
# Two-phase animation (:user -> :target): the frames play anchored on the user, then the sprite
# is instantly repositioned onto the target (rescaled for the new anchor) for the remaining frames.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.12], [1, 0.12], [2, 0.12], [0, 0.12], [1, 0.12], [2, 0.12], [3, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[3, 0.1], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/liquidation', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/liquidation'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts when the sprite teleports onto the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.92), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:liquidation, :first_use, animation_user, animation_target)
