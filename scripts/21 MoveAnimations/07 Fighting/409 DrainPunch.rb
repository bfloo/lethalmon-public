ya = Yuki::Animation
# Drain Punch — the fist arrives oversized and translucent, crushes down over six frames, then
# holds on the target while it beats like a heartbeat and drains three streams of orbs back to
# the user, who tints orange while healing.
#
# drain_punch.ogg peaks immediately with a flat plateau after, so the fist's own beat sets the
# pacing here rather than a rise in the sound, unlike the other drain moves.
#
# This is the only contact move without a user lunge: the fist is an autonomous effect anchored
# on the target, not something the user reaches into.
fist_z = 600
aura_z = 595
particle_z = 600
fist_y = -38             # strikes the target's body, not its feet
fist_delay = 0.05        # matches the sound's immediate peak
fist_zoom_in = 6.5
fist_crush = 1.45
fist_zoom = 1.7
crush_time = 0.13
settle_time = 0.07
# The heartbeat is asymmetric on purpose: a long fall (beat_down) and a short snap back
# (beat_up). Equalizing the two durations would remove the "beat" feel.
beat_down = 0.48
beat_up = 0.2
beat_count = 3
fist_opacity_low = 120
fist_opacity_high = 255
fade_time = 0.15
shake_amplitude = 3
beat_time = beat_count * (beat_down + beat_up)
shake_count = (beat_time * 27).round
aura_zoom_low = 2.5
aura_zoom_high = 5.0
aura_opacity = 195
# The tone's alpha channel is a blend ratio, not a desaturation: the shader does
# mix(frag.rgb, color.rgb, color.a). Since the aura sprite is pure white, lowering alpha here
# whitens the result rather than tinting it more strongly toward color.rgb.
aura_tone = [1.0, 0.95, 0.8, 0.55]
orb_start = 0.6
orb_count = 12
orb_step = 0.055
orb_scatter = 0.45
orb_travel = 0.45
orb_grow = 0.15
orb_zoom = 0.7
orb_arcs = [-34, 26, -20, 38, -28, 16, -42, 22, -12, 32, -24, 18]
orb_sways = [10, -16, 20, -8, 14, -20, 6, -12, 18, -10, 15, -18]
heal_start = 1.7
spark_count = 10
spark_step = 0.04
spark_life = 0.5
spark_tone = [1.0, 0.85, 0.4, 0.9]
heal_tone = [1.0, 0.72, 0.28, 0.45]  # the user turns orange, not green

# --- 1: the fist crushes onto the target, then beats and shakes ---
create_fist = ya.create_sprite(:viewport, :fist, Sprite, nil, [:load, 'moves/drain_punch_fist', :animation],
                               [:zoom=, 0], [:z=, fist_z], [:set_origin, 12, 9])
create_aura = ya.create_sprite(:viewport, 'punch_aura', Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                               [:zoom=, 0], [:z=, aura_z], [:opacity=, aura_opacity], [:set_origin, 16, 16])

fist_beats = beat_count.times.flat_map do
  [ya.opacity_change(beat_down, :fist, fist_opacity_high, fist_opacity_low),
   ya.opacity_change(beat_up, :fist, fist_opacity_low, fist_opacity_high)]
end

fist_animation = ya.player(
  ya.wait(fist_delay),
  ya.particle_on_sprite_command(:fist, :target, 0, fist_y),
  # Two-stage crush rather than a single eased zoom: no built-in distortion gives an overshoot,
  # and distortions are Procs, so a custom one can't be written here. The fall overshoots rest
  # size, the recoil settles it back.
  ya.particle_zoom(crush_time, :fist, :target, fist_zoom_in, fist_crush),
  ya.particle_zoom(settle_time, :fist, :target, fist_crush, fist_zoom),
  ya.parallel(
    ya.player(*fist_beats),
    # The shake reads the fist's position on its first update, and nothing else in this block
    # writes position (the beats touch opacity, the crush touches zoom), so the two run safely
    # in parallel.
    ya.sprite_shake(beat_time, :fist, shake_amplitude, shake_count)
  ),
  ya.opacity_change(fade_time, :fist, fist_opacity_high, 0)
)

# The aura breathes in phase with the fist: it shrinks when the fist fades in, grows back when
# it returns.
aura_animation = ya.player(
  ya.tone_animation(0, 'punch_aura', aura_tone),
  ya.wait(fist_delay),
  ya.particle_on_sprite_command('punch_aura', :target, 0, fist_y),
  ya.particle_zoom(crush_time + settle_time, 'punch_aura', :target, 0, aura_zoom_high),
  *beat_count.times.flat_map do
    [ya.particle_zoom(beat_down, 'punch_aura', :target, aura_zoom_high, aura_zoom_low),
     ya.particle_zoom(beat_up, 'punch_aura', :target, aura_zoom_low, aura_zoom_high)]
  end,
  ya.particle_zoom(fade_time, 'punch_aura', :target, aura_zoom_high, 0)
)

# --- 2: orbs emerge from the target and fly to the user ---
orbs = orb_count.times.map { |i| "drain_punch_orb_#{i}".freeze }
create_orbs = orbs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/drain_punch_orb', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

orb_animations = orbs.map.with_index do |s, i|
  # particle_move_to_sprite draws a single random pair for both start and end offsets, so
  # pre-randomizing the sprite's placement before this call would make it jump on its first
  # frame instead of drifting smoothly.
  next ya.player(
    ya.wait(orb_start + i * orb_step),
    ya.parallel(
      # A neutral wait comes first here because ya.parallel plays its first argument last, and
      # the move would otherwise overwrite the offsets that curve this orb's path.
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

# --- 3: the user sparkles and shifts to orange ---
sparks = spark_count.times.map { |i| "drain_punch_spark_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation], [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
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

# The SE only lives in the user's animation: present on both sides, it would play twice.
animation_user = ya.player(
  ya.parallel(*create_sparks),
  ya.resolved(
    ya.se_play('moves/drain_punch'),
    ya.parallel(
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

# Everything anchored on the target lives here: the fist, its aura, and the orbs pulled from it.
animation_target = ya.player(
  ya.parallel(create_fist, create_aura, *create_orbs),
  ya.resolved(
    ya.parallel(
      fist_animation,
      aura_animation,
      ya.player(ya.wait(0.5), ya.compress(0.4, :target, -0.1, 0.08, iteration: 3)),
      *orb_animations
    )
  ),
  ya.dispose_sprite(:fist),
  ya.dispose_sprite('punch_aura')
)

Battle::MoveAnimation.register_specific_animation(:drain_punch, :first_use, animation_user, animation_target)
