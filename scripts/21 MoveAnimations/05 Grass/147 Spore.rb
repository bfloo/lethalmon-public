ya = Yuki::Animation
# Spore — sleep-inducing spores released onto the target.
#
# Built on the shared powder template also used by Sleep Powder, Stun Spore and Poison Powder;
# tint alone distinguishes the four (yellow, green, purple, and this pale green for Spore).
particle_sprites = 20.times.map { |i| "particle_#{i}".freeze }
distortions = %i[POWDER_1 POWDER_2 POWDER_3 POWDER_4 POWDER_5] * 4

create_sprites_animations = particle_sprites.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation], [:opacity=, 255], [:zoom=, 0], [:set_origin, 16, 16])
end

sprite_animations = particle_sprites.map.with_index do |particle, i|
  move_animation = ya.parallel(
    ya.scalar_x_from_sprite(1.2, particle, :target, 0, 15, distortion: distortions[i]),
    ya.falling_animation(1.2, particle, :target, 80, distortion: :UNICITY_DISTORTION),
    ya.particle_zoom(1.2, particle, :target, 0.7, 0.3, distortion: :POSITIVE_OSCILLATING_16),
    ya.player(ya.wait(0.8), ya.opacity_change(0.3, particle, 255, 0))
  )

  next ya.player(
    ya.tone_animation(0, particle, [0.75, 0.98, 0.8, 0.83]),
    ya.wait(0.2 * i / 5),
    ya.particle_zoom(0, particle, :target, 0, 0.5),
    move_animation
  )
end

dispose_sprite_animations = particle_sprites.map { |s| ya.dispose_sprite(s) }

# The target takes on the powder's color and compresses horizontally, the same technique used
# by Wrap / Bind / Coil.
pokemon_animation = ya.player(
  ya.wait(0.5),
  ya.send_command_to(:target, :stop_gif_animation=, true),
  ya.send_command_to(:target, :set_tone_to, 0.75, 0.98, 0.8, 0.6),
  ya.compress(0.15, :target, -0.2, 0.2, iteration: 5),
  ya.send_command_to(:target, :reset_tone_status),
  ya.send_command_to(:target, :stop_gif_animation=, false)
)

# camera_move_animation is a no-op in 2D (center_camera returns false outside BATTLE_CAMERA_3D);
# kept for parity with the official animations and to be ready for 3D.
animation_target = ya.player(
  ya.parallel(*create_sprites_animations),
  ya.resolved(
    ya.player(ya.camera_move_animation(:target), ya.se_play('moves/spore')),
    ya.parallel(ya.wait(1.5), *sprite_animations, pokemon_animation),
    ya.camera_reset_position
  ),
  ya.parallel(*dispose_sprite_animations)
)

Battle::MoveAnimation.register_specific_animation(:spore, :first_use, ya.wait(0), animation_target)
