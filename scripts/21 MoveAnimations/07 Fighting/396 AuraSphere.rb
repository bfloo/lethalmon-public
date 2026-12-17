ya = Yuki::Animation
# Aura Sphere — a spinning charge that accelerates before releasing the sphere. The pack's own
# frame cadence is kept (0.18s down to 0.085s per frame). Sheet and anchor differ by the user's
# bank side.
frame_waits = [[0, 0.18], [1, 0.18], [0, 0.15], [1, 0.15], [0, 0.12], [1, 0.12], [0, 0.12], [1, 0.12],
               [0, 0.1], [1, 0.1], [0, 0.1], [1, 0.1], [0, 0.085], [1, 0.085], [0, 0.085], [1, 0.085],
               [2, 0.1], [3, 0.1], [4, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/aura_sphere'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/aura_sphere_0', -20, 90), # Bank 0 (player)
  build_bank.call('moves/aura_sphere_1', 120, 40)  # Bank 1 (opponent)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:aura_sphere, :first_use, animation_user, animation_target)
