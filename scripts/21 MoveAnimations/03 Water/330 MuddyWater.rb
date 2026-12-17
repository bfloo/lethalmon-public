ya = Yuki::Animation
# Muddy Water — a wave of mud crashing onto the target (11 frames, 254x150, zoom 1.55).
# Anchor and sheet (_0/_1) depend on the user's side; reuses the Surf sound effect.
frame_waits = [[0, 0.095], [1, 0.095], [2, 0.095], [3, 0.095], [4, 0.095], [5, 0.095], [6, 0.095], [7, 0.3],
               [8, 0.15], [9, 0.15], [10, 0.15]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 254, 0, 254, 150), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 254, 150], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.55, 1.55),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/surf'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/muddy_water_0', 127, 150), # Bank 0 (player)
  build_bank.call('moves/muddy_water_1', 170, 100)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:muddy_water, :first_use, animation_user, animation_target)
