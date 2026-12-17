ya = Yuki::Animation
# Scald — a jet of scalding water (7 frames, 104x90, zoom 1.35).
# Anchor and sheet (_0/_1) depend on the user's side.
frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [2, 0.1], [3, 0.1], [2, 0.1], [3, 0.1],
               [4, 0.1], [5, 0.1], [6, 0.1], [4, 0.1], [5, 0.1], [6, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/scald'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/scald_0', -20, 90), # Bank 0 (player)
  build_bank.call('moves/scald_1', 120, 60)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

# Burn status tone, delayed for the jet to reach the target.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.7), ya.status_tone(0.9, :target, :burn)))

Battle::MoveAnimation.register_specific_animation(:scald, :first_use, animation_user, animation_target)
