ya = Yuki::Animation
# Wish — created without a source sheet: a starry sky forms around the user, healing the team
# next turn.
#
# Uses star-4-ring-L, the particle shared by the heal/drain family (Moonlight, Shore Up,
# Synthesis) — keeping it exclusive to that family is what makes healing moves visually
# recognizable as a group. Stars twinkle in place rather than rising, since this is a delayed
# heal, not an escaping drain. Star waves are timed to wish.ogg's pulses (peaks at 0.00s, 1.20s,
# 1.80s, 2.40s) rather than spawning at a steady rate.
star_waves = [0.05, 1.20, 1.80, 2.40]
per_wave = 4
particle_z = 600
star_tone = [1, 0.88, 0.42, 1]

stars = (star_waves.size * per_wave).times.map { |i| "wi_star_#{i}".freeze }
create_stars = stars.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

# Sizes vary widely: that's what reads as a sky rather than a garland.
star_zoom = [0.7, 0.4, 0.55, 0.3, 0.65, 0.35, 0.5, 0.45, 0.75, 0.3, 0.6, 0.4, 0.5, 0.7, 0.35, 0.55]

star_animations = stars.map.with_index do |s, i|
  wave = i / per_wave
  next ya.player(
    ya.tone_animation(0, s, star_tone),
    ya.wait(star_waves[wave] + (i % per_wave) * 0.09),
    # Randomized broadly around the user — the sky spans more than just its body.
    ya.particle_random_sprite_command(s, :user, 1.1, 0.9),
    # SQUARE010_DISTORTION ramps 0 to 1 and back to 0, so a single particle_zoom handles both the
    # appearance and the fade, without any movement.
    ya.particle_zoom(0.65, s, :user, 0, star_zoom[i], distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

# --- Shooting star ---
# Passes diagonally above the user while the sky twinkles. It is not a single sprite but a cluster
# of particles traveling together, each slightly offset — that offset is what makes it twinkle
# rather than slide like a flat decal.
shoot_start = 0.85
shoot_travel = 0.95
shoot_from = [-150, -104]
shoot_to = [150, -62]

# Uses moves/wish_sparkle.png, a thin four-point cross, rather than the heavier ringed star used
# for the sky. Each particle both scales and rotates on its own cycle instead of only translating:
# translation alone would slide like a flat decal, while the per-particle phase offset in
# scale/rotation is what sells the twinkle.
head = 7.times.map { |i| "wi_head_#{i}".freeze }
head_offset = [[0, 0], [-9, 5], [7, -4], [-5, -7], [10, 6], [-14, -2], [13, 2]]
head_zoom = [0.5, 0.3, 0.36, 0.26, 0.24, 0.2, 0.22]
head_beats = [3, 4, 3, 5, 4, 5, 3]   # number of scale beats during the traversal

create_head = head.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/wish_sparkle', :animation],
                        [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 12, 12])
end

head_animations = head.map.with_index do |s, i|
  dx, dy = head_offset[i]
  beat = shoot_travel / (head_beats[i] * 2)
  next ya.player(
    ya.wait(shoot_start + i * 0.02),
    ya.particle_on_sprite_command(s, :user, shoot_from[0] + dx, shoot_from[1] + dy),
    ya.send_command_to(s, :zoom=, head_zoom[i]),
    ya.parallel(
      ya.move_particle_on_sprite(shoot_travel, s, :user, shoot_from[0] + dx, shoot_from[1] + dy,
                                 shoot_to[0] + dx, shoot_to[1] + dy),
      # Size beats between 40% and 100% several times during the traversal. Built from a sequence
      # of scalar calls rather than a distortion, since no distortion revisits the same value more
      # than once.
      ya.player(
        *head_beats[i].times.flat_map do
          [ya.scalar(beat, s, :zoom=, head_zoom[i], head_zoom[i] * 0.4),
           ya.scalar(beat, s, :zoom=, head_zoom[i] * 0.4, head_zoom[i])]
        end
      ),
      # rotation is in degrees. A four-point cross repeats its silhouette every 90 degrees, so a
      # half turn is enough to read as rotating smoothly.
      ya.rotation(shoot_travel, s, 0, i.even? ? 180 : -180),
      # Fades in on entry and out on exit.
      ya.player(
        ya.opacity_change(shoot_travel * 0.2, s, 0, 255),
        ya.wait(shoot_travel * 0.5),
        ya.opacity_change(shoot_travel * 0.3, s, 255, 0)
      )
    ),
    ya.dispose_sprite(s)
  )
end

# --- Trail ---
# Particles following the same path, each stopping at a different fraction of it and fading out
# there, marking the wake without needing the geometry computed separately — the same technique
# used for Fling's smoke trail.
trail_count = 12
trail = trail_count.times.map { |i| "wi_trail_#{i}".freeze }
create_trail = trail.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 8, 8])
end

trail_animations = trail.map.with_index do |s, i|
  reached = (i + 1).to_f / (trail_count + 1)
  leg = shoot_travel * reached
  stop_x = shoot_from[0] + ((shoot_to[0] - shoot_from[0]) * reached).round
  stop_y = shoot_from[1] + ((shoot_to[1] - shoot_from[1]) * reached).round
  next ya.player(
    ya.tone_animation(0, s, [1, 0.9, 0.55, 1]),
    ya.wait(shoot_start),
    ya.particle_on_sprite_command(s, :user, shoot_from[0], shoot_from[1]),
    ya.send_command_to(s, :zoom=, 0.7),
    ya.send_command_to(s, :opacity=, 210),
    ya.move_particle_on_sprite(leg, s, :user, shoot_from[0], shoot_from[1], stop_x, stop_y),
    # Shrinks and fades in place, tapering the trail.
    ya.parallel(
      ya.scalar(0.45, s, :zoom=, 0.7, 0),
      ya.opacity_change(0.45, s, 210, 0)
    ),
    ya.dispose_sprite(s)
  )
end

# Centered on the user.
animation_user = ya.player(
  ya.parallel(*create_stars, *create_head, *create_trail),
  ya.resolved(
    ya.se_play('moves/wish'),
    ya.parallel(
      *star_animations,
      *head_animations,
      *trail_animations,
      # background_dim takes an opacity between 0 and 1, not a 0-255 value: anything above 1
      # renders the background fully black. 0.6 keeps the terrain visible behind the stars. Always
      # end with an explicit dim=, 0 in addition to the fade back.
      ya.player(
        ya.wait(0.1),
        ya.background_dim(1.1, 0, 0.6),
        ya.wait(0.9),
        ya.background_dim(0.9, 0.6, 0),
        ya.send_command_to(:background, :dim=, 0)
      ),
      # The user tilts its head up toward the stars: a slow extension, not a compression.
      ya.player(ya.wait(0.3), ya.compress(0.55, :user, -0.05, 0.09, iteration: 2))
    )
  )
)

animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:wish, :first_use, animation_user, animation_target)
