ya = Yuki::Animation
# Charm — pink hearts orbit slowly around the target.
#
# Shares attract_heart.png with Attract, but with different staging: Attract makes hearts rise
# and escape upward in a burst, Charm makes fewer, bigger hearts orbit slowly around the target.
# Sharing the file is safe here since neither move will iterate on the heart's shape separately,
# only on its motion.
#
# Timed on the audio: charm.ogg peaks at 0.45s, so the hearts appear early (0.20s to 0.60s) and
# then orbit for the rest of the sound.
heart_count = 5
heart_start = 0.20
heart_step = 0.10
orbit_span = 1.65
particle_z = 600
body_y = -34

hearts = heart_count.times.map { |i| "ch_heart_#{i}".freeze }
create_hearts = hearts.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/attract_heart', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 20, 20])
end

heart_animations = hearts.map.with_index do |s, i|
  # Each heart stays within its own orbit segment: a ring, not a scatter.
  angle = i * 2 * Math::PI / heart_count
  from_x = (56 * Math.cos(angle)).round
  from_y = body_y + (34 * Math.sin(angle)).round
  to_x = (56 * Math.cos(angle + 1.9)).round
  to_y = body_y + (34 * Math.sin(angle + 1.9)).round
  next ya.player(
    ya.wait(heart_start + i * heart_step),
    ya.particle_on_sprite_command(s, :target, from_x, from_y),
    ya.particle_zoom(0.18, s, :target, 0, 1.1, distortion: :SQUARE010_DISTORTION),
    ya.parallel(
      # move_particle_on_sprite goes from one computed offset to another, which is what gives
      # the orbit its arc; radius_move would pick a random angle and scatter the ring.
      ya.move_particle_on_sprite(orbit_span, s, :target, from_x, from_y, to_x, to_y),
      ya.player(
        ya.scalar(orbit_span / 2, s, :zoom=, 1.1, 1.35),
        ya.scalar(orbit_span / 2, s, :zoom=, 1.35, 1.1)
      ),
      ya.player(ya.wait(orbit_span * 0.65), ya.opacity_change(orbit_span * 0.35, s, 255, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_hearts),
  ya.resolved(
    ya.parallel(
      *heart_animations,
      ya.player(ya.wait(0.4), ya.compress(0.4, :target, 0.07, -0.06, iteration: 3))
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/charm'),
    ya.player(ya.wait(0.12), ya.compress(0.5, :user, -0.05, 0.07, iteration: 2))
  )
)

Battle::MoveAnimation.register_specific_animation(:charm, :first_use, animation_user, animation_target)
