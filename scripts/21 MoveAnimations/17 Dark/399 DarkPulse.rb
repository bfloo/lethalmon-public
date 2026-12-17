ya = Yuki::Animation
# Dark Pulse — a dark aura pulses around the user. Sheet is laid out vertically.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.3], [1, 0.3], [2, 0.3], [3, 0.3]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, 0, i * 136, 195, 136), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dark_pulse', :animation], [:set_rect, 0, 0, 195, 136], [:zoom=, 0], [:set_origin, 97.5, 90]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/dark_pulse'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:dark_pulse, :first_use, animation_user, animation_target)
