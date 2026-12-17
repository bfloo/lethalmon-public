ya = Yuki::Animation
# Moonlight — two phases: the moon rises over the user, held for 0.8s, then the healing effect
# plays: converging circles, rising stars, and a body compression, all tinted moonlight-blue.
#
# PSDK plays no automatic animation when a Pokemon recovers HP — only the HP bar animates, with
# no sound — so this file plays the SE and visuals explicitly.
#
# The particles do not use ya.healing_particle_animation: that helper wraps its animation in a
# ya.resolved, which reapplies its start offset when woken up. Triggered after 3.2s of prior
# animation, it would fire at 6.4s instead. Creating the sprites up front (zero offset) and
# animating them directly avoids the problem.
FRAME_PATTERN = [[0, 0.15], [1, 0.15]] * 4 + [[2, 0.8]] + [[0, 0.15], [1, 0.15]] * 4
STAR_COUNT = 8
STAR_SPAWN_STEP = 0.07 # delay between two stars spawning
STAR_RISE = 50         # rise height in pixels
CIRCLE_COUNT = 12
CIRCLE_SPAWN_STEP = 0.03
CIRCLE_DISTANCE = 90 # distance the circles converge from
MOON_TONE = [0.72, 0.80, 1.00, 0.9].freeze
CIRCLE_TONE = [0.55, 0.65, 0.95, 1.0].freeze

sprite_frames = FRAME_PATTERN.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

circles = CIRCLE_COUNT.times.map { |i| "moon_circle_#{i}".freeze }
create_circles = circles.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation], [:zoom=, 0], [:set_origin, 16, 16])
end

circle_animations = circles.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, CIRCLE_TONE),
    ya.wait(i * CIRCLE_SPAWN_STEP),
    ya.parallel(
      ya.radius_move(0.5, s, :user, CIRCLE_DISTANCE, reversed: true),
      ya.particle_zoom(0.35, s, :user, 0.7, 0)
    ),
    ya.dispose_sprite(s)
  )
end

stars = STAR_COUNT.times.map { |i| "moon_star_#{i}".freeze }
create_stars = stars.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation], [:zoom=, 0], [:set_origin, 32, 32])
end

star_animations = stars.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, MOON_TONE),
    ya.wait(i * STAR_SPAWN_STEP),
    ya.particle_random_sprite_command(s, :user, 0.4, 0),
    ya.parallel(
      ya.scalar_y_from_sprite(0.9, s, :user, 0, -STAR_RISE),
      ya.particle_zoom(0.9, s, :user, 0, 0.4, distortion: :SQUARE010_DISTORTION)
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/moonlight', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 162]),
  ya.parallel(*create_circles, *create_stars),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/moonlight'),
    ya.wait(0.1),
    ya.player(*sprite_frames),   # 1. the moon rises
    ya.dispose_sprite(:sprite),
    ya.se_play('moves/recover'), # 2. the heal: sound, particles and compression together
    ya.parallel(
      ya.player(ya.wait(0.2), ya.compress(0.3, :user, 0.15, -0.4)),
      *circle_animations,
      *star_animations
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:moonlight, :first_use, animation_user, ya.wait(0.1))
