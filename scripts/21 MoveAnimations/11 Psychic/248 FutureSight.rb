ya = Yuki::Animation
# Future Sight — a brief psychic flash from the user (2 frames of 104x192). The hit itself lands
# two turns later, so only the incantation is animated here.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/future_sight', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/future_sight'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:future_sight, :first_use, animation_user, animation_target)
