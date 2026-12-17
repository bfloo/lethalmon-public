ya = Yuki::Animation
# Protect — protective barrier raised in front of the user.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.075],
               [8, 0.075], [6, 0.075], [7, 0.075], [8, 0.075], [6, 0.075], [7, 0.075], [8, 0.075]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/protect', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.85, 0.85),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/protect'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:protect, :first_use, animation_user, animation_target)
