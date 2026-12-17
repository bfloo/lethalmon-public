ya = Yuki::Animation
# Parabolic Charge — particle-only animation, no sheet from the pack.
#
# The only move that is both a drain and adjacent_all_pokemon: it hits every surrounding battler
# and heals for half the damage dealt. The animation mirrors that with a there-and-back trip — a
# ring opens from the user across the field, each hit target takes a burst, then the energy
# returns to the user in tall arcs, unlike the straight paths used by the other drains.
#
# adjacent_all_pokemon duplicates the target animation once per hit: anything that must stay
# unique (sound, ring, heal) lives in the user animation, anything that repeats per target (burst,
# orbs) lives in the target animation.
ring_z = 601           # rings are drawn above the battlers (a sprite created without z stays behind)
particle_z = 600
# --- Discharge: the ring opens outward from the user ---
# Two concentric rings, offset by 0.1s, so the wave reads as spreading rather than a flat disc.
# The radius reaches well past a single battler: this is a field-wide sweep, not a localized hit.
ring_delay = 0.06
ring_count = 14
ring_duration = 0.42
ring_radius = 96
ring_offset_y = -30    # anchors originate at the feet, so this centers the ring on the body
ring_zoom = 0.85
ring_tone = [1.0, 0.95, 0.35]
# --- Impact on each target ---
hit_delay = 0.3        # time for the ring to reach the other battlers
hit_count = 16
hit_duration = 0.4
hit_radius = 52
hit_tone = [1.0, 0.92, 0.4]
# --- The parabolic return ---
orb_start = 0.55
orb_count = 12
orb_step = 0.045
orb_scatter = 0.4
orb_travel = 0.45
orb_grow = 0.14
orb_zoom = 0.75
# These arcs make the parabola: all negative (screen y points down, so negative is up) and much
# deeper than the other drains, where values alternate sign around zero — the energy climbs in a
# high curve before falling back onto the user instead of travelling a straight line.
orb_arcs = [-72, -58, -84, -64, -50, -78, -68, -56, -88, -60, -74, -52]
orb_sways = [12, -18, 22, -9, 15, -22, 7, -14, 19, -11, 16, -20]
# --- Heal, timed to the sound's second swell ---
heal_start = 0.95
spark_count = 10
spark_step = 0.035
spark_life = 0.45
spark_tone = [1.0, 0.95, 0.45, 0.9]
heal_tone = [1.0, 0.9, 0.25, 0.45]    # the user tints electric yellow

# --- 1: the discharge ring, on the user --------------------------------
# The delay must go through delay:, never a preceding ya.wait: the helper wraps its own
# resolved, which would double the delay if stacked behind an outer wait.
# prefix: is required here since two rings run at once — without it their sprites would share
# names and the second would drive the first's particles.
discharge = ya.parallel(
  ya.impact_ring(:user, delay: ring_delay, count: ring_count, duration: ring_duration,
                 radius: ring_radius, offset_y: ring_offset_y, zoom: ring_zoom,
                 sprite: 'moves/parabolic_charge_orb', origin: 16, tone: ring_tone, z: ring_z,
                 prefix: 'parabolic_ring_out'),
  ya.impact_ring(:user, delay: ring_delay + 0.1, count: ring_count, duration: ring_duration,
                 radius: ring_radius - 26, offset_y: ring_offset_y, zoom: ring_zoom * 0.8,
                 sprite: 'moves/parabolic_charge_orb', origin: 16, tone: ring_tone, z: ring_z,
                 prefix: 'parabolic_ring_in')
)

# --- 2: the user gathers sparks and heals -------------------------------
sparks = spark_count.times.map { |i| "parabolic_spark_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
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

# The sound effect only lives in the user animation: placed in the target animation it would
# replay once per hit target, since this move is multi-target.
animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/parabolic_charge'),
    ya.parallel(
      discharge,
      # The user coils at the discharge, then releases while absorbing.
      ya.player(ya.wait(ring_delay), ya.compress(0.28, :user, -0.12, 0.1, iteration: 2)),
      ya.player(
        ya.wait(heal_start),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, *heal_tone),
        ya.wait(0.7),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      ),
      ya.player(ya.wait(heal_start + 0.2), ya.compress(0.3, :user, 0.15, -0.4)),
      *spark_animations
    )
  )
)

# --- 3: per target — the burst taken, then the orbs arcing back --------
orbs = orb_count.times.map { |i| "parabolic_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/parabolic_charge_orb', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # Orbs spawn scattered directly through the transport: particle_move_to_sprite draws a single
  # random pair for both origin and destination, so a preceding particle_random_sprite_command
  # would draw a different pair and make the orb jump on its first frame.
  next ya.player(
    ya.wait(orb_start + i * orb_step),
    ya.parallel(
      # ya.parallel plays its first argument last, so a neutral wait goes first — otherwise the
      # movement would run after the offsets and overwrite the arc they draw.
      ya.wait(orb_travel),
      ya.particle_move_to_sprite(orb_travel, s, :target, :user, orb_scatter, orb_scatter),
      ya.scalar_offset(orb_travel, s, :y, :y=, 0, orb_arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.scalar_offset(orb_travel, s, :x, :x=, 0, orb_sways[i], distortion: :SQUARE010_DISTORTION),
      ya.particle_zoom(orb_grow, s, :target, 0, orb_zoom),
      ya.player(ya.wait(orb_travel - orb_grow), ya.particle_zoom(orb_grow, s, :user, orb_zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.parallel(
      ya.impact_burst(:target, delay: hit_delay, count: hit_count, duration: hit_duration,
                      radius: hit_radius, tone: hit_tone, z: particle_z, prefix: 'parabolic_hit'),
      ya.player(ya.wait(hit_delay), ya.sprite_shake(0.32, :target, 6, 9)),
      *orb_animations
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:parabolic_charge, :first_use, animation_user, animation_target)
