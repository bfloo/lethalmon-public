ya = Yuki::Animation
# Psycho Cut — a crescent blade trails behind itself as it flies from the user across the target.
#
# The blade is a dedicated resource (psycho_cut_blade.png) even though its geometry matches Cut's
# blade: two moves iterating separately must not share one sprite file, or tuning one shifts the
# other silently.
#
# Timing is driven by two sound files: psycho_cut_part1.ogg (charge) and psycho_cut_part2.ogg
# (strike), fired back to back.
charge_end = 1.05
impact_at = 1.35
particle_z = 600
body_y = -30
psy_tone = [0.72, 0.5, 1]

# --- 1: the charge, on the user ---
# A psychic ring closes in, then a second opens as the blade is thrown. `prefix:` is required
# whenever an animation opens more than one ring, so the two calls don't share sprite names.
animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/psycho_cut_part1'),
    ya.parallel(
      ya.impact_ring(:user, delay: 0.2, count: 12, duration: 0.55, radius: 56, offset_y: body_y,
                     zoom: 0.8, tone: psy_tone, z: particle_z, prefix: 'pc_ring_a'),
      ya.impact_ring(:user, delay: 0.62, count: 12, duration: 0.5, radius: 66, offset_y: body_y,
                     zoom: 0.9, tone: psy_tone, z: particle_z, prefix: 'pc_ring_b'),
      ya.player(ya.wait(0.18), ya.sprite_shake(charge_end - 0.28, :user, 6, 10)),
      ya.player(ya.wait(0.2), ya.compress(0.28, :user, -0.08, 0.1, iteration: 3)),
      ya.player(ya.wait(charge_end), ya.se_play('moves/psycho_cut_part2')),
      ya.player(ya.wait(charge_end), ya.user_lunge(0.26, 16, -9))
    )
  )
)

# --- 2: the blade crosses the target ---
# angle= is in degrees and rotates counter-clockwise while the screen's y axis points down:
# -50 degrees orients the crescent for a downward left-to-right strike.
create_blade = ya.create_sprite(:viewport, 'pc_blade', Sprite, nil,
                                [:load, 'moves/psycho_cut_blade', :animation],
                                [:opacity=, 0], [:z=, particle_z + 5], [:set_origin, 28, 28],
                                [:angle=, -50])

blade_animation = ya.player(
  ya.wait(charge_end + 0.06),
  ya.send_command_to('pc_blade', :opacity=, 255),
  ya.parallel(
    # The blade starts well ahead of the target and passes through it: the crossing produces the
    # cut, not a static impact point.
    ya.move_particle_on_sprite(0.42, 'pc_blade', :target, -78, body_y - 54, 54, body_y + 18),
    ya.scalar(0.42, 'pc_blade', :zoom=, 1.3, 2.1),
    ya.player(ya.wait(0.26), ya.opacity_change(0.16, 'pc_blade', 255, 0))
  ),
  ya.dispose_sprite('pc_blade')
)

# Particles trailing behind the blade along its path, fading in place.
trail_count = 8
trail = trail_count.times.map { |i| "pc_trail_#{i}".freeze }
create_trail = trail.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 8, 8])
end

trail_animations = trail.map.with_index do |s, i|
  reached = (i + 1).to_f / (trail_count + 1)
  leg = 0.42 * reached
  stop_x = (-78 + 132 * reached).round
  stop_y = (body_y - 54 + 72 * reached).round
  next ya.player(
    ya.tone_animation(0, s, psy_tone + [1]),
    ya.wait(charge_end + 0.06),
    ya.particle_on_sprite_command(s, :target, -78, body_y - 54),
    ya.send_command_to(s, :zoom=, 0.8),
    ya.send_command_to(s, :opacity=, 200),
    ya.move_particle_on_sprite(leg, s, :target, -78, body_y - 54, stop_x, stop_y),
    ya.parallel(
      ya.scalar(0.35, s, :zoom=, 0.8, 0),
      ya.opacity_change(0.35, s, 200, 0)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(create_blade, *create_trail),
  ya.resolved(
    ya.parallel(
      blade_animation,
      *trail_animations,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.26, -13, 5)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.38, :target, 6, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 12, duration: 0.38, radius: 48,
                      tone: [0.8, 0.6, 1])
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:psycho_cut, :first_use, animation_user, animation_target)
