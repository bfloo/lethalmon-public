ya = Yuki::Animation
# Outrage — the user rages, wrapped in its own fury.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [0, 0.12], [1, 0.12], [0, 0.12], [1, 0.12], [0, 0.12], [1, 0.12],
               [0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [2, 0.12], [3, 0.12], [4, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/outrage', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/outrage'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.625), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:outrage, :first_use, animation_user, animation_target)
