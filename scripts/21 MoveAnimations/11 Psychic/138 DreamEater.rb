ya = Yuki::Animation
# Dream Eater — drains the target like Mega Drain, in warm yellow/orange tones with a dimmed
# background. Reuses mega_drain.ogg as-is, including its timings.
particle_z = 600
# Background dims first, then the drain starts right after, without waiting for the fade to end.
dim_level = 0.5        # 0 = normal background, 1 = fully black
dim_fade_in = 0.45
dim_hold = 3.05         # matches the sustained pull in mega_drain.ogg
dim_fade_out = 0.7
orb_count = 22
orb_start = 0.25
orb_step = 0.1
orb_scatter = 0.45
orb_travel = 0.65
orb_grow = 0.18
orb_zoom = 0.875
# One arc/sway value per orb, never a short repeating cycle, or the orbs bunch into visible groups.
orb_arcs = [-46, 34, -28, 50, -38, 20, -54, 30, -16, 44, -32,
            24, -42, 52, -22, 36, -50, 18, -34, 46, -26, 40]
orb_sways = [14, -20, 24, -10, 18, -25, 8, -16, 22, -12, 17,
             -23, 11, -19, 26, -14, 20, -9, 15, -21, 13, -18]
wave_delay = 0.4
wave_time = 2.6
heal_start = 3.1        # matches the shift in mega_drain.ogg
spark_count = 12
spark_step = 0.055
spark_life = 0.55
spark_tone = [1.0, 0.85, 0.4, 0.9]
heal_tone = [1.0, 0.72, 0.28, 0.45]

# --- 1 & 2: orbs emerge scattered across the target and drift towards the user ---
orbs = orb_count.times.map { |i| "dream_eater_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/dream_eater_orb', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # particle_move_to_sprite draws a single random offset pair for both departure and arrival, so
  # spawning the orb with a separate random placement first would make it jump on the first frame.
  next ya.player(
    ya.wait(orb_start + i * orb_step),
    ya.parallel(
      # Neutral wait first: ya.parallel plays its first argument last, so the move must not be
      # first or it would overwrite the arc/sway offsets that curve the trajectory.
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

# --- 3: the user glimmers and shifts to orange as it heals ---
sparks = spark_count.times.map { |i| "dream_eater_spark_#{i}".freeze }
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

# Background dim is a global effect: it belongs to the user's animation, played once. Declaring it
# on the target side would duplicate and re-apply it per target.
dim_animation = ya.player(
  ya.background_dim(dim_fade_in, 0, dim_level),
  ya.wait(dim_hold),
  ya.background_dim(dim_fade_out, dim_level, 0),
  # Explicit reset in addition to the fade, in case the last fade frame doesn't land exactly on 0.
  ya.send_command_to(:background, :dim=, 0)
)

animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/mega_drain'),
    ya.parallel(
      dim_animation,
      # The user brightens for the heal, then returns to its actual status tone.
      ya.player(
        ya.wait(heal_start),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, *heal_tone),
        ya.wait(1.05),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      ),
      ya.player(ya.wait(heal_start + 0.2), ya.compress(0.3, :user, 0.15, -0.4)),
      *spark_animations
    )
  )
)

# The target ripples under the psychic effect while its dreams are drained.
animation_target = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(wave_delay), ya.sprite_wave(wave_time, :target)),
      ya.player(ya.wait(0.15), ya.compress(0.45, :target, -0.1, 0.08, iteration: 6)),
      *orb_animations
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:dream_eater, :first_use, animation_user, animation_target)
