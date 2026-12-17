ya = Yuki::Animation
# Solar Beam — the ray forms then pulses on the target for a long hold (8 frames of 104x192).
# This is a charge move, but only the release is animated, not the charging turn.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075],
               [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075],
               [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075],
               [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075],
               [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.1],
               [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/solar_beam', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/solar_beam'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:solar_beam, :first_use, animation_user, animation_target)
