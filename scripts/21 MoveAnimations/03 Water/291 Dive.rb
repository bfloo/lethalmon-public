ya = Yuki::Animation
# Dive — two-turn move (submerge, then resurface) rendered as a single animation, since the engine
# only plays one animation per move use.
#
# Timing comes from the sound files, not a guessed value: dive_part1.ogg (1.77s) only has audible
# content from 0.00 to 0.90s, so dive_part2.ogg can start at 1.00s without the two overlapping.
#
# The user does not physically move to submerge: two parallel animations writing x= and y= on the
# same sprite don't compose, and the movement helpers are round-trips anyway. Submersion is instead
# rendered as a ground-ward compression plus a fade, with the water plume at the user's feet selling
# the rest.
dive_at = 0.10
surface_at = 1.00      # second sound starts here, once the first has settled
impact_at = 1.25       # dive_part2.ogg peaks 0.25s after it starts
particle_z = 600
body_y = -30           # body height, for the impact burst
water_tone = [0.42, 0.82, 1, 1]

# --- 1: submersion, user side ---
# Circle-blurry-M-2 stretched tall doubles as a water column, avoiding a dedicated resource.
plumes = 5.times.map { |i| "dv_plume_#{i}".freeze }
plume_x = [0, -26, 26, -13, 13]
plume_delay = [0, 0.07, 0.12, 0.19, 0.25]
plume_height = [2.4, 1.7, 1.7, 1.3, 1.3]

create_plumes = plumes.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 32])
end

# The same plume builder is reused for both the departure splash and the return splash; only `on`
# changes between the two calls.
# A lambda, not `def`: a top-level `def` in a script loaded by PSDK would define the method on
# Object, i.e. game-wide.
plume_player = lambda do |name, on, at, x, height, tone|
  next ya.player(
    ya.tone_animation(0, name, tone),
    ya.wait(at),
    ya.particle_on_sprite_command(name, on, x, 6),
    ya.send_command_to(name, :zoom_x=, 0.7),
    ya.send_command_to(name, :opacity=, 200),
    ya.parallel(
      ya.scalar(0.3, name, :zoom_y=, 0.2, height, distortion: :SQUARE010_DISTORTION),
      ya.player(ya.wait(0.16), ya.opacity_change(0.24, name, 200, 0))
    ),
    ya.dispose_sprite(name)
  )
end

animation_user = ya.player(
  ya.parallel(*create_plumes),
  ya.resolved(
    ya.se_play('moves/dive_part1'),
    ya.parallel(
      *plumes.map.with_index do |s, i|
        plume_player.call(s, :user, dive_at + plume_delay[i], plume_x[i], plume_height[i],
                          water_tone)
      end,
      ya.player(ya.wait(dive_at), ya.compress(0.35, :user, 0.14, -0.3)),
      ya.player(ya.wait(dive_at + 0.12), ya.opacity_change(0.28, :user, 255, 0)),
      # --- 2: resurgence ---
      ya.player(ya.wait(surface_at), ya.se_play('moves/dive_part2')),
      # Opacity is always restored explicitly, like tones: a battler left transparent by an
      # animation would stay that way for the rest of the battle.
      ya.player(ya.wait(surface_at), ya.opacity_change(0.16, :user, 0, 255)),
      ya.player(ya.wait(surface_at + 0.05), ya.compress(0.3, :user, -0.1, 0.16)),
      ya.player(ya.wait(impact_at - 0.07), ya.user_lunge(0.35, 22, -11)),
      # step (3rd argument) is in seconds.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(5, 0.075, 4)),
      # This safety net must stay delayed: inside a parallel block everything starts at t = 0, so
      # an unguarded send_command_to here would reset opacity before the fade-out even plays.
      ya.player(ya.wait(impact_at + 0.5), ya.send_command_to(:user, :opacity=, 255))
    )
  )
)

# --- Target side: return water columns and impact ---
target_plumes = 5.times.map { |i| "dv_hit_#{i}".freeze }
create_target_plumes = target_plumes.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 32])
end

animation_target = ya.player(
  ya.parallel(*create_target_plumes),
  ya.resolved(
    ya.parallel(
      *target_plumes.map.with_index do |s, i|
        plume_player.call(s, :target, impact_at + plume_delay[i], plume_x[i], plume_height[i],
                          water_tone)
      end,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.28, -15, 6)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.45, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 18, duration: 0.45, radius: 60,
                      tone: [0.5, 0.86, 1])
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:dive, :first_use, animation_user, animation_target)
