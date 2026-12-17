ya = Yuki::Animation
# Fury Attack — impact on the target (2 frames of 104x192), replayed by the engine for each hit.
animation_user = ya.wait(0.1)

sprite_frames = 2.times.flat_map { |i| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(0.12)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/fury_attack', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/fury_attack'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:fury_attack, :first_use, animation_user, animation_target)
