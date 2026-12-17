ya = Yuki::Animation
# Play Rough — a whirling scuffle on the target, with the user lunging forward.
animation_user = ya.player(ya.wait(0.15), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.4], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12], [1, 0.12],
               [2, 0.12], [1, 0.12], [2, 0.12], [0, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/play_rough', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1.5, 1.5),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/play_rough'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:play_rough, :first_use, animation_user, animation_target)
