ya = Yuki::Animation
# Acid Spray — an acid splash corroding the target's special defense.
# The anchor point and sprite sheet differ depending on the user's battle side.
frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.12], [6, 0.24]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/acid_spray'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.user_bank_relative_animation([
  build_bank.call('moves/acid_spray_0', -20, 90), # bank 0 (player side)
  build_bank.call('moves/acid_spray_1', 120, 40)  # bank 1 (enemy side)
])
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:acid_spray, :first_use, animation_user, animation_target)
