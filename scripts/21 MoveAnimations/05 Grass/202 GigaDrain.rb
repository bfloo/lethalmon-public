ya = Yuki::Animation
# Giga Drain — fully particle-based heal drain, with no static sprite sheet.
#
# Sequence: a glowing well opens at the target's feet and orbs are born around it, floating in
# place before departing; they drift to the user in a scattered swarm at varied heights; the user
# is then covered in star-shaped sparkles that appear in place and fade out while turning green.
#
# Timing follows the sound envelope rather than a fixed duration: giga_drain.ogg holds a low
# plateau (the suction) until it switches sharply to the heal cue, and the animation is stretched
# to match. Settings are local variables rather than constants so they don't collide with
# 236 Moonlight.rb, which manipulates the same kind of values.
orb_birth = -12        # spawn height relative to the target's feet (0 = feet, deep negative = body center)
particle_z = 600       # above both battlers; a sprite with no z defaults to 0 and renders behind them
well_drop = 6           # the well itself stays grounded; orbs rise up out of it
well_grow = 1.6         # the glowing well at the target's feet: grows in then fades
orb_count = 13
orb_step = 0.075        # stagger between orb births, spreading the suction phase
orb_float = 0.2         # the orb grows in place above the well before departing
orb_travel = 0.6
orb_zoom = 1.05
orb_land_y = -42        # orbs converge on the user's body, not its feet
# One value per orb rather than a repeating cycle: since every orb starts at the same point, only
# the arc distinguishes them, and a short cycle would form overlapping clumps.
# Negative = passes above the straight line, positive = below.
orb_arcs = [-58, 44, -30, 62, -46, 22, -66, 38, -18, 54, -40, 30, -52]
# Lateral sway, bell-shaped as well: without it every orb would follow the same x lane.
orb_sways = [14, -22, 26, -10, 20, -26, 8, -18, 24, -14, 18, -24, 12]
well_tone = [0.75, 1.0, 0.7, 0.85]
heal_start = 1.95        # where giga_drain.ogg switches from suction to heal
spark_count = 11
spark_step = 0.075
spark_life = 0.55        # duration of a single sparkle, appearance and fade included
spark_tone = [0.7, 1.0, 0.65, 0.9]

# --- 1: the glowing well at the target's feet ---
create_well = ya.create_sprite(:viewport, 'drain_well', Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                               [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
well_animation = ya.player(
  ya.tone_animation(0, 'drain_well', well_tone),
  ya.particle_on_sprite_command('drain_well', :target, 0, well_drop),
  ya.particle_zoom(well_grow, 'drain_well', :target, 0, 1.5, distortion: :SQUARE010_DISTORTION),
  ya.dispose_sprite('drain_well')
)

# --- 1 & 2: orbs are born around the target, float, then drift to the user ---
orbs = orb_count.times.map { |i| "drain_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/drain_orb', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # No tone_animation on the orbs, unlike the other particles in this file: moves/drain_orb.png
  # already carries its own gradient, and a tint with a gray channel at 1 would desaturate it
  # into a flat green disc with no white core or spikes.
  next ya.player(
    ya.wait(i * orb_step),
    # The orb is born exactly on the well. particle_on_sprite_command (not
    # particle_random_sprite_command) places it at the sprite's feet (y + offset); the latter
    # places it at the body's center even with proportions at 0.
    ya.particle_on_sprite_command(s, :target, 0, orb_birth),
    # It grows in place above the well while later orbs are still being born, forming the cluster.
    ya.particle_zoom(0.18, s, :target, 0, orb_zoom),
    ya.wait(orb_float),
    ya.parallel(
      # The first argument to ya.parallel is the main animation, played AFTER the others by
      # Player#update. For the offsets to apply on top of the movement (both write position), the
      # movement must be a parallel entry and specifically not the first one, or it would run
      # after them and overwrite the curve. Hence this neutral wait() placed first.
      ya.wait(orb_travel),
      # particle_move_to_sprite_offset (not particle_move_to_sprite) starts from the target's
      # feet, i.e. the well; its two offsets target the arrival point, hence the negative
      # orb_land_y that lands orbs on the user's body rather than its feet. Its from_center:
      # option is inert — PSDK never assigns it to @from_center.
      ya.particle_move_to_sprite_offset(orb_travel, s, :target, :user, 0, orb_land_y),
      # Starts from orb_birth, not 0: the movement itself repositions from the sprite's feet, so
      # without this compensation the orb would jump down on the trajectory's first frame.
      ya.scalar_offset(orb_travel, s, :y, :y=, orb_birth, orb_arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.scalar_offset(orb_travel, s, :x, :x=, 0, orb_sways[i], distortion: :SQUARE010_DISTORTION),
      ya.player(ya.wait(orb_travel - 0.18), ya.particle_zoom(0.18, s, :user, orb_zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- 3: the user is covered in sparkles and turns green ---
sparks = spark_count.times.map { |i| "drain_spark_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

spark_animations = sparks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, spark_tone),
    ya.wait(heal_start + i * spark_step),
    # Random position across the whole body: sparkles appear in place, they don't converge from outside.
    ya.particle_random_sprite_command(s, :user, 0.45, 0.5),
    ya.particle_zoom(spark_life, s, :user, 0, 0.5, distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

# The target is drained of its energy: it compresses during the suction phase.
animation_target = ya.player(
  ya.parallel(create_well, *create_orbs),
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(0.15), ya.compress(0.45, :target, -0.1, 0.08, iteration: 4)),
      well_animation,
      *orb_animations
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/giga_drain'),
    ya.parallel(
      # The user turns green for the duration of the heal, then reverts to its real status tint.
      ya.player(
        ya.wait(heal_start),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, 0.45, 0.95, 0.5, 0.45),
        ya.wait(1.2),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      ),
      ya.player(ya.wait(heal_start + 0.2), ya.compress(0.3, :user, 0.15, -0.4)),
      *spark_animations
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:giga_drain, :first_use, animation_user, animation_target)
