ya = Yuki::Animation
# Hone Claws — the user sharpens its claws.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.1], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.2],
               [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.1], [12, 0.055], [13, 0.055], [14, 0.055], [15, 0.2],
               [16, 0.055], [17, 0.055], [18, 0.055], [19, 0.1], [20, 0.055], [21, 0.055], [22, 0.055], [23, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/hone_claws', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/hone_claws'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:hone_claws, :first_use, animation_user, animation_target)
