ya = Yuki::Animation
# Harden — defensive stance on the user.
animation_target = ya.wait(0.1)

sprite_frames = 4.times.flat_map { |i| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(0.1)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/harden', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/harden'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:harden, :first_use, animation_user, animation_target)
