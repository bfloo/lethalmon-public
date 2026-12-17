ya = Yuki::Animation
# Icy Wind — a cyan mist sweeps across the target, seeded with frost crystals that form on its
# body. Built entirely from generic particles, no custom sprite for the mist itself.
#
# Multi-target move (adjacent_all_foe): the SE lives in animation_user only, otherwise the engine
# would replay it once per target hit.
#
# No status_tone here: Icy Wind lowers Speed, it inflicts no status, and that helper only applies
# to a status declared in Data/Studio/moves/. The chill is conveyed by a compress and a shake.
mist_count = 9
mist_step = 0.14
mist_travel = 1.05
particle_z = 600
mist_tone = [0.72, 0.94, 1, 1]
spark_count = 10
spark_step = 0.13
spark_start = 0.45

# --- 1: mist sweeping across the target ---
# Each layer has its own height and zoom, otherwise nine identical discs would visibly follow
# each other in a row.
mist = mist_count.times.map { |i| "iw_mist_#{i}".freeze }
mist_heights = [-6, -44, -22, -58, -12, -36, -50, -18, -30]
mist_zooms   = [3.4, 2.6, 4.0, 2.9, 3.6, 3.1, 2.4, 3.8, 3.3]

create_mist = mist.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

mist_animations = mist.map.with_index do |s, i|
  next ya.player(
    ya.wait(i * mist_step),
    ya.particle_on_sprite_command(s, :user, 0, mist_heights[i]),
    ya.tone_animation(0, s, mist_tone),
    ya.send_command_to(s, :zoom=, mist_zooms[i]),
    # Low opacity is what reads as mist rather than a solid patch: fade in, hold, fade out.
    ya.opacity_change(0.25, s, 0, 105),
    ya.parallel(
      # Overshoots the target by 40px so the mist exits the frame instead of stopping on it.
      ya.particle_move_to_sprite_offset(mist_travel, s, :user, :target, 40, mist_heights[i]),
      ya.particle_zoom(mist_travel, s, :user, mist_zooms[i], mist_zooms[i] * 1.35),
      ya.player(ya.wait(mist_travel * 0.55), ya.opacity_change(mist_travel * 0.45, s, 105, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- 2: frost crystals forming on the target ---
# Uses a dedicated crystal sprite rather than the healing-family star (star-4-ring-L is used by
# Recover, Moonlight and Giga Drain) to avoid implying a heal. No tone_animation either: the
# crystal has its own colors, and a tone whose 4th channel is 1 replaces the source color outright,
# flattening it into a flat blue with no white core or rim.
sparks = spark_count.times.map { |i| "iw_crystal_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/icy_wind_crystal', :animation],
                        [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 16, 16])
end

# Each crystal gets its own starting angle so identical rotations don't read as a repeated sprite.
crystal_angles = [0, 24, 48, 12, 36, 54, 6, 30, 42, 18]

spark_animations = sparks.map.with_index do |s, i|
  next ya.player(
    ya.send_command_to(s, :angle=, crystal_angles[i]),
    ya.wait(spark_start + i * spark_step),
    # Random position on the target's body: crystals form in place and fade, they don't converge
    # or fly off.
    ya.particle_random_sprite_command(s, :target, 0.5, 0.55),
    ya.particle_zoom(0.5, s, :target, 0, 0.6, distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_mist, *create_sparks),
  ya.resolved(
    ya.parallel(
      *mist_animations,
      *spark_animations,
      # a < 0, b > 0 compresses horizontally: the target recoils inward, then shivers.
      ya.player(ya.wait(0.55), ya.compress(0.7, :target, -0.09, 0.07, iteration: 2)),
      ya.player(ya.wait(1.15), ya.sprite_shake(0.75, :target, 5, 14))
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/icy_wind'),
    ya.player(
      ya.wait(0.1),
      ya.compress(0.35, :user, 0.1, 0.12),
      ya.compress(0.5, :user, -0.06, -0.05)
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:icy_wind, :first_use, animation_user, animation_target)
