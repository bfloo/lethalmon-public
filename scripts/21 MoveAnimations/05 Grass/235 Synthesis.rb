ya = Yuki::Animation
# Synthesis — vertical shafts of light fall onto the user, with a glowing pool at their feet.
#
# The shaft resource (synthesis_shaft.png) is drawn horizontally and rotated upright with angle=:
# a single beam resource serves every orientation, with only zoom_x controlling its length along
# its own axis, instead of maintaining a separate vertical asset.
#
# Timing follows the sound envelope: synthesis.ogg stays quiet then crosses 50% of its peak at
# 1.50s, which is where the heal actually lands. The shafts settle in before that point and the
# flash lands on the beat.
shaft_start = 0.25
heal_at = 1.50
shaft_count = 5
particle_z = 600
shaft_tone = [0.62, 1.0, 0.55, 1]

# --- 1: columns of light descend onto the user ---
shafts = shaft_count.times.map { |i| "sy_shaft_#{i}".freeze }
shaft_x = [0, -34, 34, -18, 18]
shaft_delay = [0, 0.14, 0.24, 0.38, 0.50]
shaft_len = [1.5, 1.1, 1.1, 0.85, 0.85]   # zoom_x: the shaft's length
shaft_wide = [0.9, 0.7, 0.7, 0.55, 0.55]  # zoom_y: its thickness

create_shafts = shafts.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/synthesis_shaft', :animation],
                        [:set_origin, 64, 16], [:angle=, 90], [:opacity=, 0],
                        [:z=, particle_z], [:zoom_x=, 0])
end

shaft_animations = shafts.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, shaft_tone),
    ya.wait(shaft_start + shaft_delay[i]),
    # Anchored high enough to land on the user: since its origin is at the middle of its length,
    # the offset is half of its stretched length.
    ya.particle_on_sprite_command(s, :user, shaft_x[i], -62),
    ya.send_command_to(s, :zoom_y=, shaft_wide[i]),
    ya.parallel(
      ya.particle_zoom_x(0.45, s, :user, 0, shaft_len[i], distortion: :SQUARE010_DISTORTION),
      ya.opacity_change(0.45, s, 0, 190)
    ),
    # The shafts pulse gently until the heal, then flare all at once at the flash.
    ya.opacity_change(heal_at - shaft_start - shaft_delay[i] - 0.45, s, 190, 130),
    ya.opacity_change(0.2, s, 130, 255),
    ya.opacity_change(0.6, s, 255, 0),
    ya.dispose_sprite(s)
  )
end

# --- 2: the glowing pool at the user's feet ---
create_pool = ya.create_sprite(:viewport, 'sy_pool', Sprite, nil,
                               [:load, 'Circle-blurry-M-2', :animation],
                               [:zoom=, 0], [:z=, particle_z - 5], [:set_origin, 16, 16])
pool_animation = ya.player(
  ya.tone_animation(0, 'sy_pool', shaft_tone),
  ya.wait(shaft_start),
  ya.particle_on_sprite_command('sy_pool', :user, 0, 4),
  ya.send_command_to('sy_pool', :zoom_y=, 1.1),
  ya.parallel(
    ya.particle_zoom_x(0.5, 'sy_pool', :user, 0, 3.2),
    ya.opacity_change(0.5, 'sy_pool', 0, 150)
  ),
  ya.wait(heal_at - shaft_start - 0.5),
  ya.opacity_change(0.75, 'sy_pool', 150, 0),
  ya.dispose_sprite('sy_pool')
)

# --- 3: heal sparkles ---
# Sparkles must appear in place across the user's body and fade there, never travel outward from
# it — particles leaving the healed target read as a loss of energy, the opposite of the intent.
# All of them fire after heal_at: the heal should be seen at the moment it's heard.
spark_count = 12
sparks = spark_count.times.map { |i| "sy_spark_#{i}".freeze }
create_sparks = sparks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'star-4-ring-L', :animation],
                        [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])
end

spark_animations = sparks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, [0.7, 1.0, 0.6, 1]),
    ya.wait(heal_at + i * 0.06),
    # Random position across the user's body; SQUARE010_DISTORTION ramps 0 -> 1 -> 0, so a single
    # particle_zoom call covers both the appearance and the fade.
    ya.particle_random_sprite_command(s, :user, 0.5, 0.5),
    ya.particle_zoom(0.55, s, :user, 0, 0.5, distortion: :SQUARE010_DISTORTION),
    ya.dispose_sprite(s)
  )
end

# This move targets the user (target: user): everything lives on the user's side. The target side
# gets an empty animation — without a registration, PSDK would play its PSP fallback over ours.
animation_user = ya.player(
  ya.parallel(*create_shafts, create_pool, *create_sparks),
  ya.resolved(
    ya.se_play('moves/synthesis'),
    ya.parallel(
      *shaft_animations,
      pool_animation,
      *spark_animations,
      # The user dips down then straightens up at the moment of the heal.
      ya.player(ya.wait(heal_at), ya.compress(0.35, :user, 0.12, -0.3)),
      ya.player(
        ya.wait(heal_at),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, 0.4, 0.9, 0.4, 0.45),
        ya.wait(0.9),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      )
    )
  )
)

# ya.wait(0.1), matching other user-centered moves (Swords Dance, Calm Mind). Weather moves are
# empty on both sides instead.
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:synthesis, :first_use, animation_user, animation_target)
