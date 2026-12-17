ya = Yuki::Animation
# Ancient Power — ancient rocks hurled at the target.
# Sheet and anchoring depend on the user's bank: _0 fires up-right (player side), _1 fires
# down-left (enemy side).
frame_waits = [[0, 0.2], [1, 0.2], [2, 0.2], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [7, 0.085],
               [8, 0.085]]

build_beam = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/ancient_power'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_beam.call('moves/ancient_power_0', -20, 90), # bank 0 (player side)
  build_beam.call('moves/ancient_power_1', 120, 40)  # bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:ancient_power, :first_use, animation_user, animation_target)
