ya = Yuki::Animation
# Roost — restorative rest animation for the user (heal), 9 frames of 208x192.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.225], [1, 0.125], [2, 0.125], [3, 0.125], [4, 0.125], [5, 0.3], [6, 0.15], [7, 0.15],
               [8, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/roost', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/roost'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:roost, :first_use, animation_user, animation_target)
