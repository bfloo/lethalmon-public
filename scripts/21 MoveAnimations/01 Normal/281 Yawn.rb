ya = Yuki::Animation
# Yawn — a yawn thrown toward the target (6 frames, 104x90, zoom 1.35).
#
# Anchor position (and sheet, _0/_1) differ depending on the user's side.
frame_waits = [[0, 0.2], [1, 0.2], [2, 0.2], [3, 0.12], [4, 0.12], [5, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/yawn'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/yawn_0', -20, 90), # Bank 0 (joueur)
  build_bank.call('moves/yawn_1', 120, 40)  # Bank 1 (ennemi)
])
animation_target = ya.wait(0.1)

# Sleep status tint, delayed to land after the yawn projectile finishes its 0.96s travel.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.5), ya.status_tone(0.7, :target, :sleep)))

Battle::MoveAnimation.register_specific_animation(:yawn, :first_use, animation_user, animation_target)
