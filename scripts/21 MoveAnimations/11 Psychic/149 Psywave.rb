ya = Yuki::Animation
# Psywave — a mental wave that deals variable damage (7 frames of 104x90, zoom 1.35).
# Anchor point and sprite sheet differ depending on the user's side.
frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.12], [6, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y, zoom|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, zoom, zoom),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/psywave'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/psywave_0', -20, 90, 1.35), # Bank 0 (player side)
  build_bank.call('moves/psywave_1', 120, 40, 1.35)  # Bank 1 (enemy side)
])
# Psychic ripple on the target, delayed until the wave crosses the screen.
animation_target = ya.player(ya.wait(0.5), ya.sprite_wave(1.0, :target))

Battle::MoveAnimation.register_specific_animation(:psywave, :first_use, animation_user, animation_target)
