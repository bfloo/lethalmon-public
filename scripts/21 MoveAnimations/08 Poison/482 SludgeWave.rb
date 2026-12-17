ya = Yuki::Animation
# Sludge Wave — a wave of sludge rises and washes over the field, followed by a screen shake.
# The anchor point and sprite sheet differ depending on the user's battle side.
frame_waits = [[0, 0.095], [1, 0.095], [2, 0.095], [3, 0.095], [4, 0.095], [5, 0.095], [6, 0.095], [7, 0.5],
               [8, 0.15], [9, 0.15], [10, 0.15]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 254, 0, 254, 150), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 254, 150], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.55, 1.55),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/sludge_wave'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.parallel(
  ya.user_bank_relative_animation([
    build_bank.call('moves/sludge_wave_0', 127, 150), # bank 0 (player side)
    build_bank.call('moves/sludge_wave_1', 170, 100)  # bank 1 (enemy side)
  ]),
  # Shake starts when the wave crests over the field.
  ya.player(ya.wait(1.27), ya.battle_screen_shake(6, 0.09, 3))
)
animation_target = ya.wait(0.1)

# Poison status tint still announces the possible effect even though its proc chance is low.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(1.3), ya.status_tone(0.9, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:sludge_wave, :first_use, animation_user, animation_target)
