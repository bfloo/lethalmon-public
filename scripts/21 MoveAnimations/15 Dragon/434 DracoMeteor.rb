ya = Yuki::Animation
# Draco Meteor — four waves of meteors crash onto the target, with a screen shake.
# Anchoring and sheet (_0/_1) depend on the user's bank.
frame_waits = [[0, 0.5], [1, 0.16], [2, 0.16], [3, 0.16], [4, 0.16], [1, 0.16], [2, 0.16], [3, 0.16],
               [4, 0.16], [1, 0.16], [2, 0.16], [3, 0.16], [4, 0.16], [1, 0.16], [2, 0.16], [3, 0.16],
               [4, 0.16]]

build_bank = lambda do |sheet, origin_x, origin_y, zoom|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :target, zoom, zoom),
      ya.particle_on_sprite_command(:sprite, :target),
      ya.se_play('moves/draco_meteor'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_target = ya.user_bank_relative_animation([
  build_bank.call('moves/draco_meteor_0', 104, 132, 1), # bank 0 (player side)
  build_bank.call('moves/draco_meteor_1', 104, 132, 1)  # bank 1 (enemy side)
])
animation_user = ya.player(ya.wait(0.6), ya.battle_screen_shake(16, 0.16, 3))

Battle::MoveAnimation.register_specific_animation(:draco_meteor, :first_use, animation_user, animation_target)
