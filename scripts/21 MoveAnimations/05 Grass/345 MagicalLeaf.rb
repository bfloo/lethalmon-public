ya = Yuki::Animation
# Magical Leaf — a ring of differently colored leaves orbits the user before streaking toward the
# target in curved arcs, an attack that never misses.
#
# The leaf sprite is wider than tall (drawn horizontally, with a curved tip), so its origin sits
# at (11, 8) rather than at its vertical center. Each leaf's tint uses alpha 0.55: at full alpha a
# tint replaces the sprite's color outright and would flatten its painted shading into a flat
# color; at 0.55 it blends instead, giving each leaf a distinct hue while keeping its shading.
#
# Timing follows the sound envelope: magical_leaf.ogg only crosses 50% of its peak at 1.35s and
# peaks at 1.50s, so the leaves orbit the user for a while before launching.
gather_start = 0.15
launch_at = 1.05
travel = 0.38
impact_at = launch_at + travel   # 1.43s, on the sound's peak
leaf_count = 10
particle_z = 600
body_y = -30

# One tint per leaf; the variety is what reads as the multicolor effect rather than a gradient.
leaf_tones = [
  [0.45, 1.0, 0.4, 0.55],    # green
  [0.75, 0.45, 1.0, 0.55],   # purple
  [0.4, 0.9, 1.0, 0.55],     # cyan
  [1.0, 0.92, 0.35, 0.55],   # yellow
  [1.0, 0.5, 0.8, 0.55],     # pink
  [0.6, 1.0, 0.55, 0.55],    # light green
  [0.9, 0.6, 1.0, 0.55],     # lilac
  [0.5, 1.0, 0.85, 0.55],    # turquoise
  [1.0, 0.72, 0.4, 0.55],    # orange
  [0.85, 0.95, 1.0, 0.55]    # bluish white
]

leaves = leaf_count.times.map { |i| "ml_leaf_#{i}".freeze }
create_leaves = leaves.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/magical_leaf', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 11, 8])
end

# Flight arcs, bell-shaped: without them all ten leaves would follow the same lane.
leaf_arcs = [-46, 34, -28, 52, -38, 22, -54, 40, -18, 30]

leaf_animations = leaves.map.with_index do |s, i|
  angle = i * 2 * Math::PI / leaf_count
  orbit_x = (58 * Math.cos(angle)).round
  orbit_y = body_y + (32 * Math.sin(angle)).round
  next ya.player(
    ya.tone_animation(0, s, leaf_tones[i]),
    ya.wait(gather_start + i * 0.06),
    # 1: it appears around the user and spins in place while waiting to launch.
    ya.particle_on_sprite_command(s, :user, orbit_x, orbit_y),
    ya.particle_zoom(0.18, s, :user, 0, 1.0, distortion: :SQUARE010_DISTORTION),
    ya.parallel(
      ya.wait(launch_at - gather_start - i * 0.06 - 0.18),
      # ya.rotation takes degrees.
      ya.rotation(launch_at - gather_start - i * 0.06 - 0.18, s, 0, 220)
    ),
    # 2: it streaks toward the target along an arc.
    ya.parallel(
      # Neutral wait() first: the first argument to ya.parallel plays last, so the movement must
      # come before the scalar_offset that curves it, or the arc would flatten out. scalar_offset
      # only works here because it rides alongside a movement that rewrites position every frame.
      ya.wait(travel),
      ya.particle_move_to_sprite_offset(travel, s, :user, :target, 0, body_y),
      ya.scalar_offset(travel, s, :y, :y=, orbit_y, leaf_arcs[i],
                       distortion: :SQUARE010_DISTORTION),
      ya.rotation(travel, s, 220, 580)
    ),
    ya.parallel(
      ya.particle_zoom(0.14, s, :target, 1.0, 0.4),
      ya.opacity_change(0.14, s, 255, 0)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_leaves),
  ya.resolved(
    ya.parallel(
      *leaf_animations,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.26, -12, 5)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.42, :target, 6, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 16, duration: 0.42, radius: 54,
                      tone: [0.7, 1, 0.7])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/magical_leaf'),
    # The user puffs up while gathering the leaves, then releases them.
    ya.parallel(
      ya.player(ya.wait(0.2), ya.compress(0.28, :user, -0.07, 0.09, iteration: 3)),
      ya.player(ya.wait(launch_at - 0.08), ya.compress(0.24, :user, 0.11, -0.08))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:magical_leaf, :first_use, animation_user, animation_target)
