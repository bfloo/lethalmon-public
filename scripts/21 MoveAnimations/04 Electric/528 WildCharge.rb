ya = Yuki::Animation
# Wild Charge — the user builds up charge in two beats, then rushes into the target.
#
# Two-phase animation (:user -> :target): frames play anchored on the user, then the sprite
# teleports onto the target for the second phase, rescaled onto the new anchor.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.6], [5, 0.1], [6, 0.6]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[6, 0.1], [7, 0.085], [8, 0.085], [9, 0.12], [10, 0.12]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/wild_charge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/wild_charge'),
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
  # Timed so the lunge lands during the final impact frames.
  ya.player(ya.wait(1.95), ya.user_lunge(0.35, 22, -11))
)

# Impact burst timed to the rush landing on the target.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 1.95, count: 18, radius: 55, tone: [1, 0.95, 0.4]))

Battle::MoveAnimation.register_specific_animation(:wild_charge, :first_use, animation_user, animation_target)
