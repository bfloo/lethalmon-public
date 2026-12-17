ya = Yuki::Animation
# Ice Beam — continuous beam of ice on the target (4 frames, 104x90, zoom 1.35).
# The anchor (and the sheet, _0/_1) differ depending on the user's side.
frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [2, 0.1], [3, 0.1], [2, 0.1], [3, 0.1],
               [2, 0.1], [3, 0.1], [2, 0.1], [3, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/ice_beam'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/ice_beam_0', -20, 90), # Bank 0 (joueur)
  build_bank.call('moves/ice_beam_1', 120, 40)  # Bank 1 (ennemi)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:ice_beam, :first_use, animation_user, animation_target)
