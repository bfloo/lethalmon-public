ya = Yuki::Animation
# Mega Drain — particle-only heal drain: orbs rise off the target and drift to the user, who
# flashes green while healing.
#
# Orbs must spawn scattered across the target's body rather than at a single point:
# particle_move_to_sprite draws one random origin/destination pair per call and applies it to both
# ends, so the transport animation carries its own spawn position. Preceding it with
# particle_random_sprite_command would draw a second, unrelated position and the orb would jump on
# the transport's first frame.
#
# Timing follows the sound envelope: mega_drain.ogg holds a long suction plateau before a sharp
# switch to the heal cue, so orb count and target compress cycles are sized to fill that plateau.
particle_z = 600       # above the battlers; a sprite with no z would render behind them
orb_count = 22
orb_step = 0.11        # spacing between orb births
orb_scatter = 0.45     # fraction of the target's body area orbs can spawn across
orb_travel = 0.65
orb_grow = 0.18
orb_zoom = 0.875
# Curvature: negative arcs above the straight line, positive below. One value per orb, never a
# short repeating cycle, or orbs would stack into overlapping clumps.
orb_arcs = [-46, 34, -28, 50, -38, 20, -54, 30, -16, 44, -32,
            24, -42, 52, -22, 36, -50, 18, -34, 46, -26, 40]
# Lateral sway, bell-shaped as well: without it every orb would follow the same x lane.
orb_sways = [14, -20, 24, -10, 18, -25, 8, -16, 22, -12, 17,
             -23, 11, -19, 26, -14, 20, -9, 15, -21, 13, -18]
heal_start = 3.10      # heal cue in mega_drain.ogg
spark_count = 12
spark_step = 0.055
spark_life = 0.55
spark_tone = [0.85, 0.97, 0.55, 0.9]  # yellow-green sparkle tint
heal_tone = [0.7, 0.9, 0.42, 0.45]    # tint applied to the user during the heal

# --- 1 & 2: orbs emerge from across the target and drift to the user ---
orbs = orb_count.times.map { |i| "mega_drain_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/mega_drain_orb', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # No tone_animation on the orbs: the sprite sheet already carries its own two-color gradient,
  # and tinting it would flatten it into a single flat color.
  next ya.player(
    ya.wait(i * orb_step),
    ya.parallel(
      # The first argument to ya.parallel plays last, so the movement must not be it, or it would
      # override the offsets that shape the curve. Hence this neutral wait() placed first.
      ya.wait(orb_travel),
      ya.particle_move_to_sprite(orb_travel, s, :target, :user, orb_scatter, orb_scatter),
      ya.scalar_offset(orb_travel, s, :y, :y=, 0, orb_arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.scalar_offset(orb_travel, s, :x, :x=, 0, orb_sways[i], distortion: :SQUARE010_DISTORTION),
      # The orb grows as it emerges, already drifting, and shrinks again on reaching the user.
      ya.particle_zoom(orb_grow, s, :target, 0, orb_zoom),
      ya.player(ya.wait(orb_travel - orb_grow), ya.particle_zoom(orb_grow, s, :user, orb_zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- 3: the user is covered in sparkles and turns green ---
sparks = spark_count.times.map { |i| "mega_drain_spark_#{i}".freeze }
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

# The target is drained of energy: it compresses while orbs pull away from it. Six cycles are
# needed to fill the 2.96s suction window (0.15 + 6 * 0.45).
animation_target = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(0.15), ya.compress(0.45, :target, -0.1, 0.08, iteration: 6)),
      *orb_animations
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/mega_drain'),
    ya.parallel(
      # The user turns green for the duration of the heal, then reverts to its real status tint.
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

Battle::MoveAnimation.register_specific_animation(:mega_drain, :first_use, animation_user, animation_target)
