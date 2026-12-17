ya = Yuki::Animation
# Poison Gas — toxic cloud that poisons the target with certainty. Anchor and sprite sheet differ
# by user side.
frame_waits = [[0, 0.2], [1, 0.2], [2, 0.2], [3, 0.12], [4, 0.12], [3, 0.12], [4, 0.12], [3, 0.12],
               [4, 0.12], [3, 0.12], [4, 0.12], [3, 0.12], [4, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/poison_gas'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/poison_gas_0', -20, 90), # bank 0 (player side)
  build_bank.call('moves/poison_gas_1', 120, 40)  # bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.8), ya.status_tone(1.1, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:poison_gas, :first_use, animation_user, animation_target)
