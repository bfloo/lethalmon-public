ya = Yuki::Animation
# Strength — heavy blow with a visible wind-up: golden stars and orange rings burst on the target
# on impact.
#
# Timing is driven by the two-part audio (strength_part1.ogg for the wind-up, strength_part2.ogg
# for the hit) rather than an arbitrary duration. The second sound starts at 1.05s, so the impact
# lands at 1.15s and user_lunge starts at 1.08s to peak 0.105s after the visible impact.
charge_end = 1.05
impact_at = 1.15
lunge_start = 1.08
particle_z = 600
body_y = -30
gold_tone = [1, 0.82, 0.3]

# 1: wind-up on the user side. impact_ring only expands outward from a point, so it can't produce a
# converging ring; move_particle_on_sprite is used instead, with computed origin and destination
# points for each orb.
charge_count = 12
charge_orbs = charge_count.times.map { |i| "st_charge_#{i}".freeze }
create_charge = charge_orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 8, 8])
end

charge_animations = charge_orbs.map.with_index do |s, i|
  angle = i * 2 * Math::PI / charge_count
  from_x = (72 * Math.cos(angle)).round
  from_y = body_y + (72 * Math.sin(angle) * 0.6).round
  next ya.player(
    ya.wait(0.15 + i * 0.05),
    ya.send_command_to(s, :opacity=, 255),
    ya.parallel(
      ya.move_particle_on_sprite(0.45, s, :user, from_x, from_y, 0, body_y),
      ya.scalar(0.45, s, :zoom=, 0.95, 0.2),
      ya.tone_animation(0.45, s, gold_tone + [1])
    ),
    ya.dispose_sprite(s)
  )
end

# 2: impact on the target
create_star = ya.create_sprite(:viewport, 'st_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])
create_ring = ya.create_sprite(:viewport, 'st_ring', Sprite, nil,
                               [:load, 'moves/horn_attack_ring', :animation],
                               [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 24])

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('st_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.13, 'st_star', :target, 0, 1.45, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.13, 'st_star', 0, -15)   # rotation() takes degrees
  ),
  ya.parallel(
    ya.particle_zoom(0.28, 'st_star', :target, 1.45, 1.75),
    ya.opacity_change(0.28, 'st_star', 255, 0)
  ),
  ya.dispose_sprite('st_star')
)

# Reuses the Horn Attack ring sprite rather than a dedicated resource.
ring_animation = ya.player(
  ya.wait(impact_at + 0.02),
  ya.particle_on_sprite_command('st_ring', :target, 0, body_y),
  ya.send_command_to('st_ring', :opacity=, 230),
  ya.parallel(
    ya.particle_zoom(0.34, 'st_ring', :target, 0.3, 2.0, distortion: :SQUARE010_DISTORTION),
    ya.opacity_change(0.34, 'st_ring', 230, 0)
  ),
  ya.dispose_sprite('st_ring')
)

animation_target = ya.player(
  ya.parallel(create_star, create_ring),
  ya.resolved(
    ya.parallel(
      star_animation,
      ring_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -17, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 18, duration: 0.45, radius: 62,
                      tone: gold_tone)
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_charge),
  ya.resolved(
    ya.se_play('moves/strength_part1'),
    ya.parallel(
      *charge_animations,
      # Tremor at 6px/10Hz for the whole wind-up: the setting used for a held tension, as opposed
      # to 7px/15Hz for a landed hit.
      ya.player(ya.wait(0.15), ya.sprite_shake(charge_end - 0.25, :user, 6, 10)),
      ya.player(ya.wait(0.2), ya.compress(0.7, :user, -0.09, 0.11, iteration: 2)),
      ya.player(ya.wait(charge_end), ya.se_play('moves/strength_part2')),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # step is in seconds, not a frame count.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(6, 0.075, 4))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:strength, :first_use, animation_user, animation_target)
