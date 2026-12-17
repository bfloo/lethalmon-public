ya = Yuki::Animation
# Brutal Swing — a dark magenta arc sweeps all the way around the user, a circular swing rather
# than a move toward the target.
#
# The particles trace a full circle around the user instead of a path to the target:
# move_particle_on_sprite goes from one computed offset to another, so giving each particle a
# time-staggered arc segment is enough to read as one continuous sweeping blade.
#
# Timed on the audio: the swing starts at 0.30s and reaches the target at 0.80s, the SE's peak.
# user_lunge starts at 0.72s to peak 0.095s after.
swing_start = 0.30
swing_span = 0.5
impact_at = 0.80
lunge_start = 0.72
arc_count = 14
particle_z = 600
body_y = -30
swing_tone = [0.86, 0.24, 0.62, 1]

arcs = arc_count.times.map { |i| "bs_arc_#{i}".freeze }
create_arcs = arcs.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/cut_blade', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 28, 28])
end

arc_animations = arcs.map.with_index do |s, i|
  # Each blade covers one segment of the circle; staggered in time, they draw one continuous
  # sweep. The ellipse is flattened on y to follow the ground's perspective.
  from = i * 2 * Math::PI / arc_count
  to = from + 1.5
  from_x = (66 * Math.cos(from)).round
  from_y = body_y + (36 * Math.sin(from)).round
  to_x = (66 * Math.cos(to)).round
  to_y = body_y + (36 * Math.sin(to)).round
  next ya.player(
    ya.tone_animation(0, s, swing_tone),
    # angle= takes degrees: each blade is oriented tangent to its segment, or all fourteen
    # crescents would point the same way and the circle wouldn't read.
    ya.send_command_to(s, :angle=, (-from * 180 / Math::PI - 90).round),
    ya.wait(swing_start + i * 0.03),
    ya.send_command_to(s, :opacity=, 235),
    ya.parallel(
      ya.move_particle_on_sprite(swing_span, s, :user, from_x, from_y, to_x, to_y),
      ya.scalar(swing_span, s, :zoom=, 1.1, 1.7),
      ya.player(ya.wait(swing_span * 0.5), ya.opacity_change(swing_span * 0.5, s, 235, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_arcs),
  ya.resolved(
    ya.se_play('moves/brutal_swing'),
    ya.parallel(
      *arc_animations,
      # ya.ellipse spins the user around its own position, used instead of rotating the sprite
      # itself (which the project deliberately avoids).
      ya.player(ya.wait(swing_start), ya.ellipse(swing_span, :user, 14, 7, turn: 1)),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(5, 0.07, 4))
    )
  )
)

animation_target = ya.player(
  ya.resolved(
    ya.parallel(
      # Both position-writing animations below must start at the same instant.
      ya.player(ya.wait(impact_at), ya.target_lunge(0.28, -15, 6)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.44, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 16, duration: 0.42, radius: 58,
                      tone: [0.9, 0.34, 0.68])
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:brutal_swing, :first_use, animation_user, animation_target)
