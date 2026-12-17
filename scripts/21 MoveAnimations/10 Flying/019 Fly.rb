ya = Yuki::Animation
# Fly — two-turn move: the user takes off out of reach, then dives onto the target. The engine
# only plays one animation, so both turns live inside it.
#
# Timing comes from the sound files: fly_part1.ogg has two bursts (takeoff 0.00-0.40s, wingbeat
# 1.00-1.70s) then silence, so fly_part2.ogg starts at 1.80s with no overlap. fly_part2.ogg itself
# also has two bursts, and the impact is the second one (1.10-1.70s, peaking at 1.20s), not the
# dive whistle at its start — a reminder that a global peak reading is not automatically the hit
# frame on a multi-burst sound.
leap_at = 0.10
rise_span = 1.20       # full round trip: the peak of the climb is at 0.70s
dive_sound_at = 1.80
impact_at = 3.00       # 1.80 + 1.20: the second burst of fly_part2.ogg
particle_z = 600
body_y = -32

# --- 1: takeoff ---
# Dust kicked up as the user pushes off the ground.
dust = 8.times.map { |i| "fy_dust_#{i}".freeze }
create_dust = dust.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'circle_particle', :animation],
                        [:opacity=, 0], [:z=, particle_z - 5], [:set_origin, 8, 8])
end

dust_animations = dust.map.with_index do |s, i|
  angle = i * 2 * Math::PI / 8
  next ya.player(
    ya.tone_animation(0, s, [0.86, 0.82, 0.72, 1]),
    ya.wait(leap_at + i * 0.02),
    ya.send_command_to(s, :opacity=, 190),
    ya.parallel(
      ya.move_particle_on_sprite(0.4, s, :user, 0, 4,
                                 (52 * Math.cos(angle)).round, 4 - (14 * Math.sin(angle).abs).round),
      ya.scalar(0.4, s, :zoom=, 1.3, 0.3),
      ya.opacity_change(0.4, s, 190, 0)
    ),
    ya.dispose_sprite(s)
  )
end

# --- 2: dive speed streaks ---
# Reuse the flattened hyper_beam_ray sheet, tinted, to draw speed lines without a dedicated resource.
streaks = 7.times.map { |i| "fy_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.14], [:angle=, 68])
end

streak_x = [-40, 26, -12, 44, -30, 10, -50]

streak_animations = streaks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, [0.82, 0.94, 1, 1]),
    # Staggered from the whistle to the impact: the dive takes time, and these streaks are what
    # fills the screen while the user is still off-screen.
    ya.wait(dive_sound_at + 0.15 + i * 0.12),
    ya.send_command_to(s, :opacity=, 200),
    ya.parallel(
      ya.move_particle_on_sprite(0.3, s, :target, streak_x[i], body_y - 90,
                                 streak_x[i], body_y + 10),
      ya.scalar(0.3, s, :zoom_x=, 0.6, 1.2),
      ya.opacity_change(0.3, s, 200, 0)
    ),
    ya.dispose_sprite(s)
  )
end

create_star = ya.create_sprite(:viewport, 'fy_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])
star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('fy_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.13, 'fy_star', :target, 0, 1.35, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.13, 'fy_star', 0, -16)   # rotation() takes degrees
  ),
  ya.parallel(
    ya.particle_zoom(0.3, 'fy_star', :target, 1.35, 1.65),
    ya.opacity_change(0.3, 'fy_star', 255, 0)
  ),
  ya.dispose_sprite('fy_star')
)

animation_target = ya.player(
  ya.parallel(*create_streaks, create_star),
  ya.resolved(
    ya.parallel(
      *streak_animations,
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -17, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 18, duration: 0.45, radius: 62,
                      tone: [0.85, 0.94, 1])
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_dust),
  ya.resolved(
    ya.se_play('moves/fly_part1'),
    ya.parallel(
      *dust_animations,
      # The user crouches, then rises. sprite_lunge (not user_lunge): the climb is a
      # screen-relative direction that must not flip with the user's side.
      ya.player(ya.wait(0.02), ya.compress(0.12, :user, 0.1, -0.14)),
      ya.player(ya.wait(leap_at), ya.sprite_lunge(rise_span, :user, 0, -96)),
      # sprite_lunge is a round trip peaking halfway through: fading the user out at the peak and
      # letting the invisible way down finish returns it to its exact starting position without
      # ever writing that position by hand.
      ya.player(ya.wait(leap_at + 0.28), ya.opacity_change(0.34, :user, 255, 0)),
      # --- the dive ---
      ya.player(ya.wait(dive_sound_at), ya.se_play('moves/fly_part2')),
      # The user only reappears at the very end of the dive; until then it's off-screen and the
      # speed streaks carry the motion.
      ya.player(ya.wait(impact_at - 0.42), ya.opacity_change(0.18, :user, 0, 255)),
      ya.player(ya.wait(impact_at - 0.08), ya.user_lunge(0.35, 24, -12)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(6, 0.075, 4)),
      # Safety net: opacity is restored explicitly, since a battler left transparent by an
      # animation would stay that way for the rest of the battle. It must be delayed — inside a
      # parallel every sub-animation starts at t=0, so an unguarded call here would fire before
      # the fade-out even happens and protect nothing.
      ya.player(ya.wait(impact_at + 0.5), ya.send_command_to(:user, :opacity=, 255))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:fly, :first_use, animation_user, animation_target)
