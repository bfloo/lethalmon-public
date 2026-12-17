ya = Yuki::Animation
# String Shot — a thread of silk slows the target down (9 frames of 104x90, zoom 1.35).
# Anchor point and sprite sheet differ depending on the user's side.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [5, 0.12],
               [6, 0.12], [5, 0.12], [6, 0.12], [7, 0.12], [8, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/string_shot'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/string_shot_0', -20, 90), # Bank 0 (player side)
  build_bank.call('moves/string_shot_1', 120, 40)  # Bank 1 (enemy side)
])
# At 70% through the animation, the thread tightens: same compression as Wrap and Bind.
animation_target = ya.player(ya.wait(1.16), ya.compress(0.2, :target, -0.16, 0.12, iteration: 4))

Battle::MoveAnimation.register_specific_animation(:string_shot, :first_use, animation_user, animation_target)
