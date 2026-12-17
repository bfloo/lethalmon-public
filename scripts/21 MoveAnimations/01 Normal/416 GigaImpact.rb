ya = Yuki::Animation
# Giga Impact — built entirely from drawn particles and animation primitives, no source sheet.
#
# A burst of long yellow, orange and red rays explodes on the target around an almost-white core,
# over a dimmed background.
#
# A lunge's peak sits at the middle of its duration, not its start: it must begin half its
# duration before the moment it should visually land, not at that moment itself.
charge_start = 0.10    # orbs start converging on the first audio hit
charge_travel = 0.50
charge_count = 14
charge_step = 0.045
charge_radius = 78     # orbit radius the charge orbs start from, around the user
lunge_start = 0.95
impact_at = 1.10
particle_z = 600       # without a z, a particle renders behind the battlers
body_y = -32           # user's body height; orbs converge there rather than at the feet
charge_tone = [1.0, 0.62, 0.1, 1]

# --- 1: the charge — orbs converge on the user, which vibrates ---
# Convergence rather than impact_ring: energy is gathering inward here, not spreading outward, so
# move_particle_on_sprite is used with origin and destination swapped relative to a ring effect.
orbs = charge_count.times.map { |i| "gi_charge_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 8, 8])
end

charge_animations = orbs.map.with_index do |s, i|
  angle = i * 2 * Math::PI / charge_count
  from_x = (charge_radius * Math.cos(angle)).round
  from_y = body_y + (charge_radius * Math.sin(angle) * 0.6).round # 0.6 flattens the ring vertically
  next ya.player(
    ya.wait(charge_start + i * charge_step),
    ya.send_command_to(s, :opacity=, 255),
    ya.parallel(
      ya.move_particle_on_sprite(charge_travel, s, :user, from_x, from_y, 0, body_y),
      ya.scalar(charge_travel, s, :zoom=, 0.95, 0.15),
      ya.tone_animation(charge_travel, s, charge_tone)
    ),
    ya.dispose_sprite(s)
  )
end

# --- 2: the burst on the target ---
# One large particle rather than a shower: the rays are drawn into the sprite itself. A slight
# rotation while it grows avoids the flat "sticker" look of a still image simply scaling up.
create_burst = ya.create_sprite(:viewport, 'gi_burst', Sprite, nil,
                                [:load, 'moves/giga_impact_burst', :animation],
                                [:zoom=, 0], [:opacity=, 0], [:z=, particle_z + 10],
                                [:set_origin, 48, 48])

burst_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('gi_burst', :target, 0, body_y),
  ya.send_command_to('gi_burst', :opacity=, 255),
  ya.parallel(
    ya.particle_zoom(0.30, 'gi_burst', :target, 0, 1.45, distortion: :SQUARE010_DISTORTION),
    # rotation works in degrees, not radians.
    ya.rotation(0.30, 'gi_burst', 0, 14)
  ),
  ya.parallel(
    ya.particle_zoom(0.45, 'gi_burst', :target, 1.45, 1.7),
    ya.opacity_change(0.45, 'gi_burst', 255, 0)
  ),
  ya.dispose_sprite('gi_burst')
)

# --- Target side: burst, knockback, debris ---
animation_target = ya.player(
  create_burst,
  ya.resolved(
    ya.parallel(
      burst_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.30, -16, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.55, :target, 7, 15)),
      # Debris burst stays behind the battlers (no z:), matching the rest of the impact-burst moves.
      ya.impact_burst(:target, delay: impact_at + 0.05, count: 22, duration: 0.5, radius: 72,
                      tone: [1, 0.72, 0.2])
    )
  )
)

# --- User side: charge, lunge, screen shake, background ---
# Screen shake always lives on the user side: it's a global effect, and the engine duplicates the
# target animation once per target hit, which would shake the screen twice in a double battle.
animation_user = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.se_play('moves/giga_impact'),
    ya.parallel(
      *charge_animations,
      # The user winds up during the charge, then lunges.
      ya.player(ya.wait(charge_start), ya.sprite_shake(0.75, :user, 6, 10)),
      ya.player(ya.wait(charge_start + 0.1), ya.compress(0.6, :user, -0.08, 0.10, iteration: 2)),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # battle_screen_shake(count, step, amplitude): step is the duration of one oscillation in
      # seconds, not an intensity factor. Validated values across the project keep step between
      # 0.06 and 0.21s; only amplitude follows the 2-6 scale. Amplitude 6 matches Self-Destruct
      # and Explosion, the only other moves at that tier.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(10, 0.08, 6)),
      # Background dims during the charge and recovers after impact. Always end with an explicit
      # dim=, 0 in addition to the fade back, to guarantee the state is reset.
      ya.player(
        ya.wait(charge_start),
        ya.background_dim(0.7, 0, 0.55),
        ya.wait(0.35),
        ya.background_dim(0.5, 0.55, 0),
        ya.send_command_to(:background, :dim=, 0)
      )
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:giga_impact, :first_use, animation_user, animation_target)
