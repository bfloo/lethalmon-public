ya = Yuki::Animation
# Absorb — particle-only animation, modeled on Giga Drain (05 Grass/202 GigaDrain.rb).
#
# Unlike Giga Drain, orbs emerge scattered across the whole target sprite rather than from a
# single well, and are smaller and slightly slower — a lighter, more diffuse absorption. Palette
# is white/yellow/brown instead of green.
#
# Orbs spawn scattered with no separate placement step: particle_move_to_sprite draws a single
# random pair for both origin and destination, so the transport carries its own random birth
# point. Placing the orb first with particle_random_sprite_command would draw a different random
# pair and make it jump on the trajectory's first frame. As a side effect, the same draw — scaled
# by the destination sprite's size — also scatters the landing points on the user's body, so no
# separate landing offset is needed.
particle_z = 600       # above the battlers (a sprite created without z stays behind)
orb_count = 13
orb_step = 0.095       # spawns spread out to ~1.14s, keeping the suction phase visually busy
orb_scatter = 0.45     # portion of the target's body where orbs can spawn
orb_travel = 0.7       # slightly slower than Giga Drain (0.6)
orb_grow = 0.18
orb_zoom = 0.7         # smaller than Giga Drain (1.05)
# Same curve convention as Giga Drain: negative passes above the straight line, positive below.
# Amplitudes are gentler than Giga Drain's, since the random spawn points already spread the flow
# and the arcs only need to add the curve. Always one value per orb, never a short repeating cycle.
orb_arcs = [-40, 30, -24, 44, -32, 18, -48, 26, -14, 38, -28, 20, -36]
orb_sways = [12, -18, 22, -8, 16, -22, 6, -14, 20, -10, 15, -20, 9]
heal_start = 1.95      # where absorb.ogg turns from suction into payoff
spark_count = 11
spark_step = 0.065     # tighter than Giga Drain (0.075): absorb.ogg is 0.12s shorter
spark_life = 0.55
spark_tone = [1.0, 0.93, 0.5, 0.9]   # yellowish sparks, not green
heal_tone = [0.95, 0.85, 0.35, 0.45] # the user tints yellow instead of green

# --- 1 & 2: orbs emerge scattered from the target and drift towards the user ---
orbs = orb_count.times.map { |i| "absorb_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/absorb_orb', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # No tone_animation on the orbs: moves/absorb_orb.png already carries its own gradient, and a
  # tone would desaturate it first.
  next ya.player(
    ya.wait(i * orb_step),
    ya.parallel(
      # ya.parallel plays its first argument last, so the movement must not be first — otherwise
      # it would run after the offsets and overwrite the curve. Hence this neutral wait, as in
      # Leech Seed and Giga Drain.
      ya.wait(orb_travel),
      ya.particle_move_to_sprite(orb_travel, s, :target, :user, orb_scatter, orb_scatter),
      ya.scalar_offset(orb_travel, s, :y, :y=, 0, orb_arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.scalar_offset(orb_travel, s, :x, :x=, 0, orb_sways[i], distortion: :SQUARE010_DISTORTION),
      # The orb grows while emerging from the body, already drifting, and shrinks back on landing.
      ya.particle_zoom(orb_grow, s, :target, 0, orb_zoom),
      ya.player(ya.wait(orb_travel - orb_grow), ya.particle_zoom(orb_grow, s, :user, orb_zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- 3: the user gathers sparks and tints yellow ---
sparks = spark_count.times.map { |i| "absorb_spark_#{i}".freeze }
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

# The target is drained of energy: it compresses inward while the orbs pull away from it.
animation_target = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(0.15), ya.compress(0.45, :target, -0.1, 0.08, iteration: 4)),
      *orb_animations
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/absorb'),
    ya.parallel(
      # The user tints yellow for the duration of the heal, then reverts to its actual status tone.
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

Battle::MoveAnimation.register_specific_animation(:absorb, :first_use, animation_user, animation_target)
