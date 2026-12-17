ya = Yuki::Animation
# Leech Life — fully particle-based drain, matching the mechanics of `05 Grass/071 Absorb.rb`: a
# spike flies from the user to the target, vanishes on impact into a small shockwave ring, then
# orbs of two colors and two sizes drift back from the target to the user and heal it.
particle_z = 600       # above the battlers; a sprite with no explicit z renders behind them
spike_z = 601
spike_delay = 0.15
spike_travel = 0.5
impact_at = 0.65
ring_z = 599
ring_time = 0.3
ring_zoom_in = 0.15
ring_zoom_out = 0.7
impact_y = -30         # the spike strikes the target's body

orb_count = 14
orb_start = 0.75
orb_step = 0.065
orb_scatter = 0.45
orb_travel = 0.7
orb_grow = 0.18
orb_zoom_big = 0.7
orb_zoom_small = 0.45
big_every = 3           # roughly one large orb out of three
# One arc/sway value per orb, never a short repeating cycle, or the orbs bunch into visible groups.
orb_arcs = [-40, 30, -24, 44, -32, 18, -48, 26, -14, 38, -28, 20, -36, 34]
orb_sways = [12, -18, 22, -8, 16, -22, 6, -14, 20, -10, 15, -20, 9, -16]
heal_start = 2.35
spark_count = 11
spark_step = 0.06
spark_life = 0.55
spark_tone = [1.0, 0.8, 0.45, 0.9]
heal_tone = [0.95, 0.65, 0.3, 0.45]

# --- 1: the spike flies from the user to the target ---
# Bank-relative: one sprite per side, origin pinned on the tip (pixel-measured) so the tip is what
# lands on the target. particle_move_to_sprite with zero offsets goes from the user's center to
# the target's center, matching a melee-style projectile path.
build_spike = lambda do |sheet, tip_x, tip_y|
  next ya.player(
    ya.create_sprite(:viewport, :spike, Sprite, nil, [:load, sheet, :animation],
                     [:zoom=, 0], [:z=, spike_z], [:set_origin, tip_x, tip_y]),
    ya.resolved(
      ya.wait(spike_delay),
      ya.particle_zoom(0, :spike, :user, 1, 1),
      ya.particle_move_to_sprite(spike_travel, :spike, :user, :target, 0, 0)
    ),
    ya.dispose_sprite(:spike)
  )
end

spike_animation = ya.user_bank_relative_animation([
  build_spike.call('moves/leech_life_0', 22, 1),  # Bank 0: tip points up-right
  build_spike.call('moves/leech_life_1', 0, 12)   # Bank 1: tip points down-left
])

# --- 2: a small shockwave where the spike disappears ---
# Reuses moves/horn_attack_ring.png at a much smaller zoom.
ring_animation = ya.player(
  ya.create_sprite(:viewport, :ring, Sprite, nil, [:load, 'moves/horn_attack_ring', :animation],
                   [:opacity=, 0], [:zoom=, 0], [:z=, ring_z], [:set_origin, 32, 24]),
  ya.resolved(
    ya.particle_on_sprite_command(:ring, :target, 0, impact_y),
    ya.wait(impact_at),
    ya.send_command_to(:ring, :opacity=, 255),
    ya.parallel(
      ya.wait(ring_time), # neutral first argument: ya.parallel plays its first argument last
      ya.scalar(ring_time, :ring, :zoom=, ring_zoom_in, ring_zoom_out),
      ya.opacity_change(ring_time, :ring, 255, 0)
    )
  ),
  ya.dispose_sprite(:ring)
)

# --- 3: orbs rise from the target back to the user ---
orbs = orb_count.times.map { |i| "leech_orb_#{i}".freeze }
create_orbs = orbs.map.with_index do |s, i|
  sheet = i.even? ? 'moves/leech_life_orb_a' : 'moves/leech_life_orb_b'
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, sheet, :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  zoom = (i % big_every).zero? ? orb_zoom_big : orb_zoom_small
  # No tone_animation here: both orb sprites already carry their own color, and a tone whose 4th
  # channel is 1 would replace it outright.
  next ya.player(
    ya.wait(orb_start + i * orb_step),
    ya.parallel(
      # Neutral wait first: ya.parallel plays its first argument last, so the move must not be
      # first or it would overwrite the arc/sway offsets that curve the trajectory.
      ya.wait(orb_travel),
      # particle_move_to_sprite draws a single random offset pair for both departure and arrival,
      # so spawning the orb with a separate random placement first would make it jump on frame one.
      ya.particle_move_to_sprite(orb_travel, s, :target, :user, orb_scatter, orb_scatter),
      ya.scalar_offset(orb_travel, s, :y, :y=, 0, orb_arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.scalar_offset(orb_travel, s, :x, :x=, 0, orb_sways[i], distortion: :SQUARE010_DISTORTION),
      ya.particle_zoom(orb_grow, s, :target, 0, zoom),
      ya.player(ya.wait(orb_travel - orb_grow), ya.particle_zoom(orb_grow, s, :user, zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- 4: the user glimmers and reddens as it heals ---
sparks = spark_count.times.map { |i| "leech_spark_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

spark_animations = sparks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, spark_tone),
    ya.wait(heal_start + i * spark_step),
    ya.particle_random_sprite_command(s, :user, 0.45, 0.5),
    ya.particle_zoom(spark_life, s, :user, 0, 0.5, distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

# The target shrinks in on itself from the bite, drained of energy.
animation_target = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(impact_at), ya.compress(0.45, :target, -0.1, 0.08, iteration: 4)),
      ring_animation,
      *orb_animations
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/leech_life'),
    ya.parallel(
      spike_animation,
      # The user reddens for the heal, then returns to its actual status tone.
      ya.player(
        ya.wait(heal_start),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, *heal_tone),
        ya.wait(0.9),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      ),
      ya.player(ya.wait(heal_start + 0.2), ya.compress(0.3, :user, 0.15, -0.4)),
      *spark_animations
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:leech_life, :first_use, animation_user, animation_target)
