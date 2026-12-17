ya = Yuki::Animation
# Tailwind — cyan wind sweeping across the screen behind the user, boosting the team's speed
# (a buff, not an attack).
#
# tailwind_part1.ogg is a continuous 3.00s gust with no transient, and tailwind_part2.ogg is a
# short gust peaking at 0.15s that marks the effect settling in, started at 1.90s once the wind is
# at full strength. The two intentionally overlap: the rule against overlapping sounds only
# applies to sounds with a sharp transient, not to a steady pad like part1.
gust_end = 1.90
streak_count = 14
particle_z = 600
wind_tone = [0.6, 0.94, 1, 1]

# Wind streaks reuse the flattened hyper_beam_ray sheet, tinted cyan. They pass BEHIND the user,
# hence a z lower than a battler's (a battler is 501 + its bank position).
streaks = streak_count.times.map { |i| "tw_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.12])
end

streak_y = [-8, -30, -52, -18, -40, -62, -4, -26, -48, -14, -36, -58, -22, -44]

streak_animations = streaks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, wind_tone),
    ya.wait(0.1 + i * 0.13),
    ya.send_command_to(s, :opacity=, 200),
    # Streaks travel from behind the user to the front: a tailwind pushes from behind regardless
    # of side, so the direction is screen-relative, not bank-relative.
    ya.parallel(
      ya.move_particle_on_sprite(0.55, s, :user, -110, streak_y[i], 110, streak_y[i]),
      ya.scalar(0.55, s, :zoom_x=, 0.4, 1.3),
      ya.player(ya.wait(0.3), ya.opacity_change(0.25, s, 200, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_streaks),
  ya.resolved(
    ya.se_play('moves/tailwind_part1'),
    ya.parallel(
      *streak_animations,
      # Gust marking the effect taking hold.
      ya.player(ya.wait(gust_end), ya.se_play('moves/tailwind_part2')),
      # Wind ring around the user when the gust lands.
      ya.impact_ring(:user, delay: gust_end, count: 14, duration: 0.5, radius: 92, offset_y: -24,
                     zoom: 0.75, tone: [0.65, 0.95, 1], z: particle_z, prefix: 'tw_gust'),
      # The user is pushed forward by its own wind, then settles.
      ya.player(ya.wait(0.2), ya.compress(0.47, :user, 0.06, -0.05, iteration: 3)),
      ya.player(ya.wait(gust_end), ya.compress(0.4, :user, -0.08, 0.1))
    )
  )
)

# Target is all_ally: nothing plays on the opposing side.
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:tailwind, :first_use, animation_user, animation_target)
