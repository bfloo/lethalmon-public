ya = Yuki::Animation
# Confuse Ray — a confusing ray fired at the target.
# Anchoring and sheet (_0/_1) depend on the user's bank.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [7, 0.12],
               [8, 0.12], [9, 0.12], [10, 0.12], [11, 0.12], [12, 0.12], [13, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/confuse_ray'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/confuse_ray_0', -20, 90), # bank 0 (player side)
  build_bank.call('moves/confuse_ray_1', 120, 40)  # bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

# Confusion status tint, timed after the ray has crossed the screen.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.7), ya.status_tone(0.9, :target, :confusion)))

Battle::MoveAnimation.register_specific_animation(:confuse_ray, :first_use, animation_user, animation_target)
