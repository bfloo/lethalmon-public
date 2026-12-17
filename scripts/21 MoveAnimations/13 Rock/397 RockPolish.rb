ya = Yuki::Animation
# Rock Polish — the user gives itself a sparkling polish.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.14], [1, 0.14], [2, 0.14], [3, 0.14], [4, 0.14], [5, 0.14], [6, 0.14], [7, 0.1],
               [8, 0.1], [9, 0.1], [10, 0.1], [11, 0.1], [12, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/rock_polish', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/rock_polish'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:rock_polish, :first_use, animation_user, animation_target)
