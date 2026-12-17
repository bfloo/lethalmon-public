ya = Yuki::Animation
# Roar — howl that drives the target away (3 frames of 208x192, zoom 1).
#
# Anchor point and sheet differ per bank: sheet _1 is a horizontally mirrored copy of the artwork,
# needed because the source art faces right and would otherwise point the wrong way when played
# from the enemy side.
frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1, 1),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.send_command_to(:user, :cry),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/roar_0', 104, 132), # Bank 0 (player side)
  build_bank.call('moves/roar_1', 104, 132)  # Bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:roar, :first_use, animation_user, animation_target)
