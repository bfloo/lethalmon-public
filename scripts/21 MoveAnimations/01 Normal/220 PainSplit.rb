ya = Yuki::Animation
# Pain Split — a balance scale pools both battlers' HP together.
#
# Both banks share a single sheet; only the sprite origin changes per bank, since the drawing
# travels between the two battlers and has no inherent facing to flip.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 2, 2),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/pain_split'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/pain_split', 10, 80), # Bank 0 (player)
  build_bank.call('moves/pain_split', 70, 40)  # Bank 1 (enemy)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:pain_split, :first_use, animation_user, animation_target)
