ya = Yuki::Animation
# Flame Charge — the user charges wrapped in fire, then impacts the target, lunging on impact.
#
# Two-phase animation (:user -> :target): frames play on one anchor, then the sprite jumps
# instantly to the next anchor, rescaled accordingly.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15], [6, 0.15], [7, 0.15],
                 [8, 0.15], [9, 0.15], [10, 0.15], [11, 0.6]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[11, 0.6], [12, 0.1], [13, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/flame_charge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/flame_charge'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts the moment the impact jumps to the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(2.35), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:flame_charge, :first_use, animation_user, animation_target)
