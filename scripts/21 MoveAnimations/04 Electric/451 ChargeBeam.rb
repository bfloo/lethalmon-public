ya = Yuki::Animation
# Charge Beam — a short charge-up followed by a flickering beam towards the target (8 frames,
# 104x90, zoom 1.35).
#
# The anchor point (and the _0/_1 sheet) differ depending on the user's bank.
frame_waits = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.4], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1],
               [6, 0.1], [7, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/charge_beam'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/charge_beam_0', -20, 90), # Bank 0 (player)
  build_bank.call('moves/charge_beam_1', 110, 50)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:charge_beam, :first_use, animation_user, animation_target)
