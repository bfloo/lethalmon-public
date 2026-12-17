ya = Yuki::Animation
# Venoshock — toxic sludge drenches the target.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.075],
               [8, 0.075], [9, 0.075], [10, 0.075], [11, 0.075], [12, 0.075], [13, 0.075], [14, 0.075], [15, 0.075],
               [16, 0.075], [17, 0.075], [18, 0.075], [19, 0.075], [20, 0.075], [21, 0.075], [22, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/venoshock', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.65, 0.65),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/venoshock'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Poison status tint starts once the drenching animation is already underway.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.5), ya.status_tone(0.9, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:venoshock, :first_use, animation_user, animation_target)
