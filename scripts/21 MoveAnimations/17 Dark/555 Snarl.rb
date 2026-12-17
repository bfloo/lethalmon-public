ya = Yuki::Animation
# Snarl — dark concentric shockwave rings radiate from the user, using its cry as the sound.
#
# `send_command_to(:user, :cry, true)` plays the cry at a lower pitch, for a threatening growl —
# the same pattern as Growl, Roar, Hyper Voice, Echoed Voice and Bug Buzz. The signature does not
# take a volume argument: passing a number is silently read as the pitch flag.
#
# Since there is no fixed sound file, there is no audio profile to time against — cry duration
# varies per species — so the animation just runs a fixed ~1.4s regardless.
#
# Each ring is doubled for visibility: a light violet ring leads, a darker one follows close
# behind. The light edge is what separates the wave from the background; the dark body alone
# would be invisible against a dark battle scene.
wave_count = 4
wave_step = 0.17
wave_span = 0.55
particle_z = 600
body_y = -30
dark_tone = [0.16, 0.05, 0.26, 1]   # near-black violet: the wave's body
edge_tone = [0.72, 0.42, 1.0, 1]    # light violet: the edge that makes it visible

# Each wave is two rings, the light one just ahead of the dark one. horn_attack_ring.png is
# already a flattened ring (64x48), which gives it the ground-level perspective a shockwave
# needs instead of expanding on a vertical plane.
rings = (wave_count * 2).times.map { |i| "sn_ring_#{i}".freeze }
create_rings = rings.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/horn_attack_ring', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 24])
end

ring_animations = rings.map.with_index do |s, i|
  wave = i / 2
  edge = i.odd?                      # odd index is the light edge ring
  # The edge ring starts 0.04s before the dark body and grows slightly larger, so it stays ahead
  # throughout the expansion instead of being swallowed by it.
  start_at = 0.1 + wave * wave_step - (edge ? 0.04 : 0)
  final_zoom = (edge ? 3.4 : 3.1) + wave * 0.35
  next ya.player(
    ya.tone_animation(0, s, edge ? edge_tone : dark_tone),
    ya.wait(start_at),
    ya.particle_on_sprite_command(s, :user, 0, body_y),
    ya.send_command_to(s, :opacity=, edge ? 210 : 245),
    ya.parallel(
      # SQUARE010_DISTORTION expands fast then slows down, which reads as a shockwave rather
      # than a circle growing at a constant rate.
      ya.particle_zoom(wave_span, s, :user, 0.25, final_zoom,
                       distortion: :SQUARE010_DISTORTION),
      ya.player(ya.wait(wave_span * 0.35),
                ya.opacity_change(wave_span * 0.65, s, edge ? 210 : 245, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_rings),
  ya.resolved(
    ya.send_command_to(:user, :cry, true),
    ya.parallel(
      *ring_animations,
      ya.impact_burst(:user, delay: 0.12, count: 14, duration: 0.5, radius: 72,
                      tone: [0.34, 0.14, 0.46], prefix: 'sn_shard'),
      # compress runs for duration x iteration: 0.16 x 3 = 0.48s.
      ya.player(ya.wait(0.06), ya.compress(0.16, :user, 0.11, 0.09, iteration: 3)),
      ya.player(ya.wait(0.08), ya.sprite_shake(0.7, :user, 5, 12))
    )
  )
)

# Multi-target move (adjacent_all_foe): the cry lives on the user side so the engine doesn't
# replay it once per opponent. The target reacts when the first wave reaches it, around 0.45s.
# Both position-writing animations below must start at the same instant.
animation_target = ya.player(
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(0.45), ya.sprite_shake(0.5, :target, 6, 14)),
      ya.player(ya.wait(0.45), ya.compress(0.15, :target, -0.09, 0.07, iteration: 2))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:snarl, :first_use, animation_user, animation_target)
