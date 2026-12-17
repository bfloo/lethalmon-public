ya = Yuki::Animation
# Flamethrower — stream of flame from the user towards the target (7 frames of 104x90, zoom 1.35).
# The sheet and anchor differ by side: _0 is the player (fired towards the upper right), _1 is
# the enemy (fired towards the lower left).
frame_order = [0, 1, 2, 3] + [2, 3] * 6 + [4, 5, 6] * 2

build_beam = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_order.flat_map { |i| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(0.1)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/flamethrower'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_beam.call('moves/flamethrower_0', -20, 90), # Bank 0 (player)
  build_beam.call('moves/flamethrower_1', 120, 60)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:flamethrower, :first_use, animation_user, animation_target)
