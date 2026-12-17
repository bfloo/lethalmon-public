ya = Yuki::Animation
# Water Pulse — a ripple of water from the user towards the target (7 frames, 104x90, zoom 1.35).
# Sheet and anchor depend on the user's side: _0 = player (fires up-right), _1 = enemy (fires down-left).
frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [0, 0.1], [1, 0.1], [2, 0.1], [3, 0.15], [4, 0.15],
               [5, 0.15], [6, 0.15]]

build_beam = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/water_pulse'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_beam.call('moves/water_pulse_0', -20, 90), # Bank 0 (player)
  build_beam.call('moves/water_pulse_1', 120, 40)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:water_pulse, :first_use, animation_user, animation_target)
