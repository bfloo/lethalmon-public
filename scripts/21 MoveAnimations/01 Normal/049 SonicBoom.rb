ya = Yuki::Animation
# Sonic Boom — shockwave crossing the screen, fixed-damage move (4 frames of 104x90, zoom 1.35).
# Anchor point and sheet (_0/_1) differ per bank.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12], [1, 0.12], [2, 0.12], [3, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/sonic_boom'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/sonic_boom_0', -20, 90), # Bank 0 (player side)
  build_bank.call('moves/sonic_boom_1', 120, 40)  # Bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:sonic_boom, :first_use, animation_user, animation_target)
