ya = Yuki::Animation
# Double Team — the user vibrates in place fast enough to look like several bodies at once,
# rendered as horizontal streak sprites plus a wide, fast lateral shake. No clones are drawn:
# animation resources are Marshal-dumped at registration time, so nothing can read a battler's
# bitmap at runtime to duplicate it — a fast, wide shake combined with horizontal streaks reads
# the same way without any cloning machinery.
blur_end = 2.40
streak_count = 12
particle_z = 600
body_y = -30

# --- horizontal streaks ---
# Reuses the flattened hyper_beam_ray sheet, as in Brave Bird and Fly: a plain light tube read
# as a speed streak without a dedicated resource.
streaks = streak_count.times.map { |i| "dt_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.1])
end

streak_y = [-6, -20, -34, -48, -12, -26, -40, -54, -16, -30, -44, -8]

streak_animations = streaks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, [1, 1, 1, 1]),
    ya.wait(0.12 + i * 0.16),
    ya.particle_on_sprite_command(s, :user, 0, body_y + streak_y[i] / 2),
    ya.send_command_to(s, :opacity=, 190),
    ya.parallel(
      ya.scalar(0.3, s, :zoom_x=, 0.3, 0.95),
      ya.opacity_change(0.3, s, 190, 0)
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_streaks),
  ya.resolved(
    ya.se_play('moves/double_team'),
    ya.parallel(
      *streak_animations,
      # Wide and fast (11px / 22Hz), well beyond a hit's shake (7px / 15Hz): the speed itself is
      # what reads as multiple bodies. Must be the only animation writing the user's position for
      # the whole duration.
      ya.player(ya.wait(0.1), ya.sprite_shake(blur_end, :user, 11, 22)),
      ya.player(ya.wait(0.1), ya.compress(blur_end / 6, :user, -0.05, 0.04, iteration: 6))
    )
  )
)

# User-centered move, the target receives nothing.
animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:double_team, :first_use, animation_user, animation_target)
