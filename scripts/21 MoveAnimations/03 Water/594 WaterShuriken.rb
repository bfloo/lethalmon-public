ya = Yuki::Animation
# Water Shuriken — three water stars thrown at the target in quick succession, each spinning in
# flight and splashing on arrival, echoing the move's 2-5 hit / +1 priority nature.
#
# The `moves/water_shuriken.png` sprite (48x48) is a generated four-bladed star with a central
# hole, which is what reads correctly once the sprite is spinning fast on screen.
#
# Timing is locked to the SE: water_shuriken.ogg has a plateau up to 0.80s, then a sharp peak from
# 1.15 to 1.30s. The third (final) shuriken lands on that peak; the other two are staggered before it.
shuriken_z = 601       # in front of the battlers; a sprite without a z stays behind them
splash_z = 600
count = 3
travel = 0.42          # flight duration, same for all three
starts = [0.1, 0.42, 0.76]   # staggered departures; the 3rd lands at 1.18s, on the SE peak
scatter = 0.32         # dispersion of the start and end points
spin = 1080            # three full turns during the flight
grow = 0.1
shuriken_zoom = 0.95
# Three different arc heights so the three trajectories don't overlap. scalar_offset curves the
# path without shifting it, since particle_move_to_sprite recomputes the position every frame.
arcs = [-26, -14, -34]
splash_count = 12
splash_duration = 0.34
splash_radius = 34
splash_tone = [0.55, 0.85, 1.0]  # same light blue as the Crabhammer splash

shurikens = count.times.map { |i| "water_shuriken_#{i}".freeze }
create_shurikens = shurikens.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/water_shuriken', :animation],
                        [:zoom=, 0], [:z=, shuriken_z], [:set_origin, 24, 24])
end

# One shuriken: spawns near the user, spins its way to the target, disappears on arrival.
# particle_move_to_sprite draws a single random offset pair applied to both endpoints, so it
# already carries its own dispersion; preceding it with a separate random placement would make
# the sprite jump on its first frame.
flights = shurikens.map.with_index do |s, i|
  next ya.player(
    ya.wait(starts[i]),
    ya.parallel(
      # Neutral wait first: ya.parallel plays its first argument last, so the movement would
      # otherwise overwrite the offset that curves the trajectory.
      ya.wait(travel),
      ya.particle_move_to_sprite(travel, s, :user, :target, scatter, scatter),
      ya.scalar_offset(travel, s, :y, :y=, 0, arcs[i], distortion: :SQUARE010_DISTORTION),
      ya.rotation(travel, s, 0, spin),
      ya.particle_zoom(grow, s, :user, 0, shuriken_zoom),
      ya.player(ya.wait(travel - grow), ya.particle_zoom(grow, s, :target, shuriken_zoom, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# One splash per shuriken, timed to when it reaches the target.
# prefix: is required whenever an animation calls impact_burst more than once, otherwise the
# sprite names collide in the resolver. The delay must go through delay:, not a preceding
# ya.wait: the helper already wraps a resolved block, so an outer wait would double it.
splashes = count.times.map do |i|
  next ya.impact_burst(:target, delay: starts[i] + travel, count: splash_count,
                       duration: splash_duration, radius: splash_radius, tone: splash_tone,
                       z: splash_z, prefix: "water_shuriken_splash_#{i}")
end

# The SE only lives in the user's animation: if present on both sides it would play twice.
animation_user = ya.se_play('moves/water_shuriken')

# Everything else is anchored on the target — the shurikens arrive there, the splashes spawn there.
# The move only ever hits one target (adjacent_pokemon), so nothing needs to be duplicated.
animation_target = ya.player(
  ya.parallel(*create_shurikens),
  ya.resolved(
    ya.parallel(
      ya.wait(0.1), # neutral first argument (see note on flights above)
      *flights,
      *splashes,
      # The target reacts on the last shuriken, the one that lands on the SE peak.
      ya.player(ya.wait(starts.last + travel), ya.sprite_shake(0.24, :target, 5, 7))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:water_shuriken, :first_use, animation_user, animation_target)
