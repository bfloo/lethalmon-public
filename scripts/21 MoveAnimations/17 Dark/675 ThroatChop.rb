ya = Yuki::Animation
# Throat Chop — a red-orange slash streaks toward the target's throat, trailing dark streaks.
#
# Reuses moves/cut_blade.png tinted red. The same crescent shape backs Cut (white/green) and
# Psycho Cut (violet); tint alone tells the three apart, which is safe here since none of them
# will iterate on the crescent's shape, only on its color and motion.
#
# Timed on the audio: the blade launches at 0.42s and hits at 0.70s, the SE's peak. user_lunge
# starts at 0.62s to peak 0.095s after the impact.
slash_start = 0.42
impact_at = 0.70
lunge_start = 0.62
particle_z = 600
body_y = -34           # aims at the throat, higher than most impact points
chop_tone = [1, 0.34, 0.18, 1]

create_blade = ya.create_sprite(:viewport, 'tc_blade', Sprite, nil,
                                [:load, 'moves/cut_blade', :animation],
                                [:opacity=, 0], [:z=, particle_z + 5], [:set_origin, 28, 28],
                                # angle= takes degrees: -80 for a near-vertical blade that sweeps
                                # horizontally across the target's throat.
                                [:angle=, -80])

blade_animation = ya.player(
  ya.tone_animation(0, 'tc_blade', chop_tone),
  ya.wait(slash_start),
  ya.send_command_to('tc_blade', :opacity=, 255),
  ya.parallel(
    ya.move_particle_on_sprite(0.34, 'tc_blade', :target, -70, body_y, 46, body_y + 6),
    ya.scalar(0.34, 'tc_blade', :zoom=, 1.2, 2.0),
    ya.player(ya.wait(0.22), ya.opacity_change(0.12, 'tc_blade', 255, 0))
  ),
  ya.dispose_sprite('tc_blade')
)

streak_count = 6
streaks = streak_count.times.map { |i| "tc_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.1])
end

streak_y = [-6, -18, 4, -26, -12, 0]

streak_animations = streaks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, [0.32, 0.14, 0.2, 1]),
    ya.wait(slash_start + 0.04 + i * 0.035),
    ya.send_command_to(s, :opacity=, 190),
    ya.parallel(
      ya.move_particle_on_sprite(0.26, s, :target, -80, body_y + streak_y[i],
                                 40, body_y + streak_y[i]),
      ya.scalar(0.26, s, :zoom_x=, 0.5, 1.15),
      ya.opacity_change(0.26, s, 190, 0)
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(create_blade, *create_streaks),
  ya.resolved(
    ya.parallel(
      blade_animation,
      *streak_animations,
      # Both position-writing animations below must start at the same instant.
      ya.player(ya.wait(impact_at), ya.target_lunge(0.26, -14, 4)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.4, :target, 7, 15)),
      # Horizontal compression (a < 0, b > 0), same as Uproar and Wrap: the target chokes and
      # narrows in on itself rather than being crushed to the ground.
      # compress runs for duration x iteration: 0.16 x 3 = 0.48s.
      ya.player(ya.wait(impact_at + 0.1), ya.compress(0.16, :target, -0.1, 0.08, iteration: 3)),
      ya.impact_burst(:target, delay: impact_at, count: 14, duration: 0.4, radius: 52,
                      tone: [1, 0.4, 0.24])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/throat_chop'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(5, 0.07, 4))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:throat_chop, :first_use, animation_user, animation_target)
