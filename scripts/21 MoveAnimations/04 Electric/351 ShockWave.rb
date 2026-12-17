ya = Yuki::Animation
# Shock Wave — the user gathers a charge, then three waves of lightning radiate out from the
# target in sequence.
#
# The orbs converge on the user while charging (energy gathering, same construction as the Giga
# Impact and Strength charge) but radiate outward from the target on each wave, since an electric
# discharge spreads from its point of contact rather than pulling inward.
charge_start = 0.10
charge_end = 1.90
waves = [1.95, 2.80, 3.20]     # onset of each wave, already synced to the track
wave_radius = [46, 60, 78]     # each wave opens wider than the previous one
wave_count = [10, 12, 14]
wave_zoom = [0.75, 0.9, 1.1]
particle_z = 600
body_y = -30
spark_tone = [1, 0.86, 0.28]

# --- 1: the charge, on the user ---
orb_count = 12
orbs = orb_count.times.map { |i| "sw_charge_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil,
                        [:load, 'moves/parabolic_charge_orb', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

charge_animations = orbs.map.with_index do |s, i|
  angle = i * 2 * Math::PI / orb_count
  from_x = (76 * Math.cos(angle)).round
  from_y = body_y + (46 * Math.sin(angle)).round
  next ya.player(
    # Spread across the whole charge window (0.10 to 1.55s) rather than its first second, so the
    # charge keeps the screen busy right up to the first wave.
    ya.wait(charge_start + i * 0.12),
    ya.send_command_to(s, :opacity=, 255),
    ya.parallel(
      ya.move_particle_on_sprite(0.4, s, :user, from_x, from_y, 0, body_y),
      ya.scalar(0.4, s, :zoom=, 0.9, 0.2)
    ),
    ya.dispose_sprite(s)
  )
end

# --- 2, 3 and 4: the three waves, on the target ---
# Each wave is a ring pulling away from the body, backed by a ground ring and a spark burst.
# prefix: is required throughout: six effects from the same family run in a single animation, and
# without it their sprite names would collide in the resolver.
create_rings = waves.each_index.map do |i|
  next ya.create_sprite(:viewport, "sw_ring_#{i}", Sprite, nil,
                        [:load, 'moves/horn_attack_ring', :animation],
                        [:zoom=, 0], [:z=, particle_z - 5], [:set_origin, 32, 24])
end

ground_rings = waves.map.with_index do |at, i|
  name = "sw_ring_#{i}"
  next ya.player(
    ya.tone_animation(0, name, [1, 0.92, 0.3, 1]),
    ya.wait(at),
    ya.particle_on_sprite_command(name, :target, 0, 4),
    ya.send_command_to(name, :opacity=, 230),
    ya.parallel(
      ya.particle_zoom(0.4, name, :target, 0.3, 1.6 + i * 0.5,
                       distortion: :SQUARE010_DISTORTION),
      ya.opacity_change(0.4, name, 230, 0)
    ),
    ya.dispose_sprite(name)
  )
end

animation_target = ya.player(
  ya.parallel(*create_rings),
  ya.resolved(
    ya.parallel(
      *ground_rings,
      # Orb rings radiate outward from a point, which is exactly the shape of a discharge.
      *waves.map.with_index do |at, i|
        ya.impact_ring(:target, delay: at, count: wave_count[i], duration: 0.4,
                       radius: wave_radius[i], offset_y: body_y, zoom: wave_zoom[i],
                       sprite: 'moves/parabolic_charge_orb', origin: 16, z: particle_z,
                       prefix: "sw_wave_#{i}")
      end,
      *waves.map.with_index do |at, i|
        ya.impact_burst(:target, delay: at, count: 10 + i * 3, duration: 0.4,
                        radius: wave_radius[i], tone: spark_tone, prefix: "sw_spark_#{i}")
      end,
      # One short shake per wave, starting with it: two animations writing the same sprite's
      # position must never overlap.
      *waves.map { |at| ya.player(ya.wait(at), ya.sprite_shake(0.32, :target, 6, 18)) },
      # Only the last wave knocks the target back — it's the one that actually lands the hit.
      ya.player(ya.wait(waves.last), ya.target_lunge(0.26, -11, 0))
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_orbs),
  ya.resolved(
    ya.se_play('moves/shock_wave'),
    ya.parallel(
      *charge_animations,
      # The user coils during the charge, then releases on the first wave.
      ya.player(ya.wait(charge_start), ya.compress(0.3, :user, -0.07, 0.09, iteration: 3)),
      ya.player(ya.wait(charge_end), ya.compress(0.22, :user, 0.1, -0.07)),
      # One screen shake per wave, growing stronger each time.
      # step is the duration of a single oscillation in seconds, not the whole shake.
      *waves.map.with_index { |at, i| ya.player(ya.wait(at), ya.battle_screen_shake(4, 0.06, 2 + i)) }
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:shock_wave, :first_use, animation_user, animation_target)
