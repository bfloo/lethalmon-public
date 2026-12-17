ya = Yuki::Animation
# Tackle — basic physical hit: the user lunges into the target on contact (3 frames of 104x192).
animation_user = ya.user_lunge(0.35, 22, -11)

sprite_frames = 3.times.flat_map { |i| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(0.085)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/tackle', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/tackle'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:tackle, :first_use, animation_user, animation_target)
