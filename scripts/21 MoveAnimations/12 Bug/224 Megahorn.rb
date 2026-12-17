ya = Yuki::Animation
# Megahorn — horn thrust into the target, with the user lunging forward in parallel.
# Anchoring and sheet (_0/_1) depend on the user's bank.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/megahorn'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.parallel(
  ya.user_bank_relative_animation([
    build_bank.call('moves/megahorn_0', -20, 90), # bank 0 (player side)
    build_bank.call('moves/megahorn_1', 120, 40)  # bank 1 (enemy side)
  ]),
  ya.user_lunge(0.35, 22, -11)
)
animation_target = ya.wait(0.1)

# The horn is a 0.48s bank-relative projectile: the impact burst fires when it reaches the
# target, on the last frame.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.4, count: 20, radius: 60, tone: [0.8, 1, 0.35]))

Battle::MoveAnimation.register_specific_animation(:megahorn, :first_use, animation_user, animation_target)
