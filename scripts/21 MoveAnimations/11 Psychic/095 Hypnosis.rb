ya = Yuki::Animation
# Hypnosis — hypnotic waves fired at the target (11 frames, 104x90, zoom 1.35).
# The anchor point and sprite sheet (_0/_1) depend on the user's bank.
frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15], [6, 0.35], [7, 0.15],
               [8, 0.15], [9, 0.15], [10, 0.15]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/hypnosis'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/hypnosis_0', -20, 90), # Bank 0 (player)
  build_bank.call('moves/hypnosis_1', 120, 40)  # Bank 1 (enemy)
])
# The target's sprite ripples when the waves reach it (00 Helpers/003 SpriteWave.rb).
animation_target = ya.player(ya.wait(0.8), ya.sprite_wave(1.2, :target))

# Status tint (00 Helpers/005 StatusTone.rb), timed to the ripple above since both start once the
# wave has crossed the screen (0.8s).
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.8), ya.status_tone(1.0, :target, :sleep)))

Battle::MoveAnimation.register_specific_animation(:hypnosis, :first_use, animation_user, animation_target)
