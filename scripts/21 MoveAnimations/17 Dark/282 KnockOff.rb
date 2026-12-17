ya = Yuki::Animation
# Knock Off — a hammer strike knocks the held item loose. Sheet is laid out vertically.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.2]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, 0, i * 95, 100, 95), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/knock_off', :animation], [:set_rect, 0, 0, 100, 95], [:zoom=, 0], [:set_origin, 50, 95]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/knock_off'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:knock_off, :first_use, animation_user, animation_target)
