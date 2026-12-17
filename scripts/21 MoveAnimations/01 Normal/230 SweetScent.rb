ya = Yuki::Animation
# Sweet Scent — a pink cloud spreads over the target, seeded with pale rising bubbles.
#
# adjacent_all_foe move: the SE is declared on the user side, not the target side, otherwise the
# engine would replay it once per hit target — same precaution as Icy Wind, Rock Slide, Blizzard,
# Magnitude and Twister.
cloud_count = 8
cloud_step = 0.11
cloud_grow = 0.9
particle_z = 600
scent_tone = [1, 0.62, 0.82, 1]

# The cloud: Circle-blurry-M-2 heavily enlarged and made very transparent, like Icy Wind's mist.
# Sizes and heights vary so it doesn't read as eight identical discs.
clouds = cloud_count.times.map { |i| "ss_cloud_#{i}".freeze }
cloud_x = [0, -34, 32, -18, 22, -40, 38, -8]
cloud_y = [-18, -6, -30, -42, -12, -24, -36, -50]
cloud_zoom = [3.6, 2.8, 3.2, 2.4, 3.4, 2.6, 3.0, 2.2]

create_clouds = clouds.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

cloud_animations = clouds.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, scent_tone),
    ya.wait(0.1 + i * cloud_step),
    ya.particle_on_sprite_command(s, :target, cloud_x[i], cloud_y[i]),
    ya.send_command_to(s, :zoom=, 0.6),
    # Low opacity is what separates a scent from a stain. The cloud swells as it fades.
    ya.opacity_change(0.25, s, 0, 95),
    ya.parallel(
      ya.scalar(cloud_grow, s, :zoom=, 0.6, cloud_zoom[i]),
      ya.player(ya.wait(cloud_grow * 0.4), ya.opacity_change(cloud_grow * 0.6, s, 95, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# Pale bubbles, much smaller than the cloud, rising slowly.
bubble_count = 9
bubbles = bubble_count.times.map { |i| "ss_bubble_#{i}".freeze }
create_bubbles = bubbles.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 8, 8])
end

# particle_on_sprite_command anchors at the feet; particle_random_sprite_command anchors at body
# center (y - bitmap.height / 2) instead — use the former here so bubbles start at the ground.
bubble_x = [0, -30, 26, -16, 34, -38, 12, -22, 40]
bubble_y = [-2, 4, -6, 2, -4, 6, 0, -8, 4]

bubble_animations = bubbles.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, [1, 0.78, 0.9, 1]),
    ya.wait(0.35 + i * 0.14),
    ya.particle_on_sprite_command(s, :target, bubble_x[i], bubble_y[i]),
    ya.parallel(
      ya.particle_zoom(1.45, s, :target, 0, 0.85, distortion: :SQUARE010_DISTORTION),
      # move_particle_on_sprite sets an absolute position, unlike scalar_offset which adds its
      # delta every frame and would send the bubble off screen. The rise is bounded to 30px, about
      # the height of a battler's body.
      ya.move_particle_on_sprite(1.45, s, :target, bubble_x[i], bubble_y[i],
                                 bubble_x[i], bubble_y[i] - 30)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_clouds, *create_bubbles),
  ya.resolved(
    ya.parallel(
      *cloud_animations,
      *bubble_animations,
      # The target grows languid: a slow, soft, repeated compression.
      ya.player(ya.wait(0.6), ya.compress(0.47, :target, 0.06, -0.05, iteration: 3))
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/sweet_scent'),
    ya.player(ya.wait(0.08), ya.compress(0.5, :user, 0.08, 0.06, iteration: 2))
  )
)

Battle::MoveAnimation.register_specific_animation(:sweet_scent, :first_use, animation_user, animation_target)
