ya = Yuki::Animation
# Splash — the user flops around, to no effect.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.18], [1, 0.18], [2, 0.18], [0, 0.18], [1, 0.18], [2, 0.18], [0, 0.18], [1, 0.18],
               [2, 0.18]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/splash', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 142]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/splash'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:splash, :first_use, animation_user, animation_target)
