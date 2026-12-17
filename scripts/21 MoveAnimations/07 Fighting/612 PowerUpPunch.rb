ya = Yuki::Animation
# Power Up Punch — the user charges for a long windup, then the effect lands on the target with
# an impact and the user's lunge.
#
# The frames play in two phases (:user, then :target): partway through, the sprite is instantly
# repositioned onto the new anchor and rescaled, rather than moving there.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.055],
                 [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[11, 0.2], [12, 0.085], [13, 0.085], [14, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/power_up_punch', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/power_up_punch'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts exactly when the effect teleports onto the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.805), ya.user_lunge(0.35, 22, -11))
)

# Impact lands when the effect teleports onto the target.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.8, tone: [1, 0.65, 0.2]))

Battle::MoveAnimation.register_specific_animation(:power_up_punch, :first_use, animation_user, animation_target)
