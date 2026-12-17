ya = Yuki::Animation
# Horn Leech — draining move: wooden horns strike the target and stay planted, then a stream of
# green orbs travels from the target back to the user, who heals as they arrive.
#
# The wood sprite is a single still image per side (not a frame sheet), so anchoring and the
# impact-star positions are bank-relative and use separate coordinates for bank 0 and bank 1.
horns_z = 600          # horns render above the battlers
burst_z = 602          # impact stars above the horns
particle_z = 600
horns_delay = 0.05
# Anchor offset per user bank (user_bank_relative_animation resolves :user.bank, so "target is
# the enemy" is bank 0 and "target is the player" is bank 1).
horns_offsets = [
  [0, -13],  # Bank 0 (target = enemy)
  [19, -42]  # Bank 1 (target = player)
]
horns_zoom_in = 2.6    # horns arrive oversized
horns_crush = 1.32     # then overshoot below resting size before settling, to sell the weight
horns_zoom = 1.15
crush_time = 0.14
settle_time = 0.06
plant_time = 0.62      # horns stay planted and vibrate while the drain plays out
horns_shake = 2        # tight vibration: they're stuck in the target, not bouncing
horns_fade = 0.18
burst_at = 0.19
burst_stagger = 0.04
burst_life = 0.34
burst_zoom = 0.8
orb_start = 0.52
orb_count = 12
orb_step = 0.038
orb_scatter = 0.45
orb_travel = 0.32
orb_grow = 0.12
orb_zoom = 0.7
orb_arcs = [-30, 24, -18, 34, -26, 14, -38, 20, -10, 28, -22, 16]
orb_sways = [9, -14, 18, -7, 12, -18, 5, -11, 16, -9, 13, -16]
heal_start = 1.2
spark_count = 10
spark_step = 0.035
spark_life = 0.45
spark_tone = [0.72, 1.0, 0.5, 0.9]
heal_tone = [0.45, 0.95, 0.4, 0.45]   # user tints green while healing
lunge_at = 0.175

# --- 1: the horns strike the target and stay planted --------------------
# The two sheets differ by horn orientation per side, so creation stays bank-relative.
create_horns = ya.user_bank_relative_animation([
  ya.create_sprite(:viewport, :horns, Sprite, nil, [:load, 'moves/horn_leech_0', :animation],
                   [:zoom=, 0], [:z=, horns_z], [:set_origin, 27, 31]), # Bank 0 (player)
  ya.create_sprite(:viewport, :horns, Sprite, nil, [:load, 'moves/horn_leech_1', :animation],
                   [:zoom=, 0], [:z=, horns_z], [:set_origin, 27, 31])  # Bank 1 (enemy)
])

# The sequence is identical on both sides, only the anchor differs, hence a lambda fed into a
# second user_bank_relative_animation — two such calls can coexist, each resolving :user.bank
# independently.
build_horns = lambda do |offset_x, offset_y|
  next ya.player(
    ya.wait(horns_delay),
    ya.particle_on_sprite_command(:horns, :target, offset_x, offset_y),
    # Crush in two stages: no built-in distortion gives an overshoot-and-settle ease, and
    # distortions are Procs (not Marshal-dumpable), so a custom one can't be written either.
    ya.particle_zoom(crush_time, :horns, :target, horns_zoom_in, horns_crush),
    ya.particle_zoom(settle_time, :horns, :target, horns_crush, horns_zoom),
    # sprite_shake records the horns' position on its first update; nothing else must write to
    # it afterward.
    ya.sprite_shake(plant_time, :horns, horns_shake, (plant_time * 22).round),
    ya.opacity_change(horns_fade, :horns, 255, 0)
  )
end

horns_animation = ya.user_bank_relative_animation(
  horns_offsets.map { |offset_x, offset_y| build_horns.call(offset_x, offset_y) }
)

# --- 2: two comic-burst stars, one at each horn tip --------------------
# Points are the horn tips in sheet pixels, converted to a screen offset via the sprite's origin
# (27, 31) and resting zoom (1.15): offset = horns_offset + (pixel - origin) * zoom. The two
# sheets are not a 180-degree rotation of one another, so each side has its own pair.
burst_points = [
  [[29, -21], [-6, -44]], # Bank 0 (target = enemy), anchor (0, -13)
  [[-10, -31], [25, -8]]  # Bank 1 (target = player), anchor (19, -42)
]
burst_sprites = %i[burst_a burst_b].freeze

create_bursts = burst_sprites.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/comic_burst', :animation],
                        [:zoom=, 0], [:z=, burst_z], [:set_origin, 32, 32])
end

# One branch per side: only the positions change, hence a lambda rather than two blocks.
build_bursts = lambda do |points|
  next ya.parallel(
    # parallel() plays its first argument last, so a neutral wait leads here.
    ya.wait(0.1),
    *burst_sprites.each_with_index.map do |s, i|
      next ya.player(
        ya.wait(burst_at + i * burst_stagger),
        ya.particle_on_sprite_command(s, :target, *points[i]),
        ya.particle_zoom(burst_life, s, :target, 0, burst_zoom, distortion: :SQUARE010_DISTORTION)
      )
    end
  )
end

burst_animation = ya.user_bank_relative_animation(burst_points.map { |points| build_bursts.call(points) })

# --- 3: green orbs stream from the target back to the user -------------------
orbs = orb_count.times.map { |i| "horn_leech_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/horn_leech_orb', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # particle_move_to_sprite draws a single random pair for both start and end position;
  # pre-placing the sprite randomly would make it jump on the first frame.
  next ya.player(
    ya.wait(orb_start + i * orb_step),
    ya.parallel(
      # Neutral wait leads (parallel plays its first argument last), otherwise the movement
      # would overwrite the offsets meant to curve the trajectory.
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

# --- 4: the user sparkles green and heals -------------
sparks = spark_count.times.map { |i| "horn_leech_spark_#{i}".freeze }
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

# SE only in animation_user: present on both sides it would play twice.
animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/horn_leech'),
    ya.parallel(
      ya.player(ya.wait(lunge_at), ya.user_lunge(0.35, 22, -11)),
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

# Everything anchored on the target lives here: the horns, the two impact stars and the orbs.
animation_target = ya.player(
  ya.parallel(create_horns, *create_bursts, *create_orbs),
  ya.resolved(
    ya.parallel(
      horns_animation,
      burst_animation,
      ya.player(ya.wait(0.2), ya.compress(0.35, :target, -0.1, 0.08, iteration: 3)),
      *orb_animations
    )
  ),
  ya.dispose_sprite(:horns),
  *burst_sprites.map { |s| ya.dispose_sprite(s) }
)

Battle::MoveAnimation.register_specific_animation(:horn_leech, :first_use, animation_user, animation_target)
