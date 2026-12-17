ya = Yuki::Animation
# Taunt — the user provokes, then the target reacts with annoyance.
# Bank-relative animation (sheets _0/_1) in two phases (:user -> :target): frames play on the
# first anchor, then the sprite teleports instantly to the next.
frame_waits_1 = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.4]]
frame_waits_2 = [[5, 0.075], [6, 0.075], [7, 0.075], [8, 0.075], [9, 0.075], [10, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
  sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/taunt'),
      ya.wait(0.1),
      *sprite_frames_1,
      ya.particle_on_sprite_command(:sprite, :target),
      ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
      *sprite_frames_2
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/taunt_0', 52, 132), # bank 0 (player side)
  build_bank.call('moves/taunt_1', 52, 132)  # bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:taunt, :first_use, animation_user, animation_target)
