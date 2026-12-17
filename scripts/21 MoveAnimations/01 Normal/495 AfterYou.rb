ya = Yuki::Animation
# After You (Après Vous) — a courteous bow: the user offers the turn to the target with a small
# golden sparkle flourish, a trail of light crossing over to them, and a soft landing so "handing
# over the turn" reads even though nothing here deals damage. No dedicated sheet exists for this
# move, so everything is built from generic particles (star-4-ring-L, circle_particle), the same
# technique Wish uses for its starry sky.
PARTICLE_Z = 600
FLOURISH_TONE = [1, 0.86, 0.5, 1]
TRAIL_TONE = [0.85, 0.7, 1, 1]

# --- User: a small courtly bow, ringed with golden sparkles ---
ring_count = 6
ring = ring_count.times.map { |i| "ay_ring_#{i}".freeze }
create_ring = ring.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation],
                        [:zoom=, 0], [:z=, PARTICLE_Z], [:set_origin, 32, 32])
end
ring_zoom = [0.55, 0.4, 0.5, 0.35, 0.45, 0.3]
ring_animations = ring.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, FLOURISH_TONE),
    ya.wait(i * 0.06),
    ya.particle_random_sprite_command(s, :user, 0.7, 0.5),
    # SQUARE010_DISTORTION ramps 0 to 1 and back to 0, handling both the sparkle's appearance and
    # its fade in a single call, like Wish's sky.
    ya.particle_zoom(0.45, s, :user, 0, ring_zoom[i], distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_ring),
  ya.resolved(
    ya.se_play('moves/charm'),
    ya.parallel(
      *ring_animations,
      # A polite dip forward then back up — an extension, not a crushed compress like a hit would use.
      ya.player(ya.wait(0.05), ya.compress(0.3, :user, 0.05, -0.09, iteration: 2))
    )
  )
)

# --- Target: a trail of light crosses over, then lands as a soft violet-gold sparkle ---
trail_count = 8
trail = trail_count.times.map { |i| "ay_trail_#{i}".freeze }
create_trail = trail.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:zoom=, 0], [:z=, PARTICLE_Z], [:set_origin, 8, 8])
end
trail_animations = trail.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, TRAIL_TONE),
    ya.wait(0.35 + i * 0.045),
    ya.send_command_to(s, :zoom=, 0.55),
    ya.send_command_to(s, :opacity=, 220),
    ya.parallel(
      ya.particle_move_to_sprite(0.4, s, :user, :target, 0.5, 0.6),
      ya.scalar(0.4, s, :zoom=, 0.55, 0.15)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_trail),
  ya.resolved(
    ya.parallel(
      *trail_animations,
      # delay:, not a preceding ya.wait — impact_ring carries its own ya.resolved internally, and a
      # wait placed before the call would double that delay (see 00 Helpers/006 ImpactBurst.rb).
      ya.impact_ring(:target, delay: 0.65, count: 8, duration: 0.5, radius: 32, zoom: 0.6,
                     tone: [0.9, 0.75, 1], z: PARTICLE_Z),
      # A small nod: "well, go ahead."
      ya.player(ya.wait(0.7), ya.compress(0.25, :target, 0.04, -0.06))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:after_you, :first_use, animation_user, animation_target)
