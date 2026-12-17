ya = Yuki::Animation
# Brave Bird — dive attack with 120 power and recoil: the animation must show both the charge
# and the price paid for it.
#
# After the impact, the user takes damage in turn (shake and compression) — without this recoil
# beat, the move would just play like a plain dive with no downside.
#
# The speed streaks reuse the Hyper Beam ray sheet (moves/hyper_beam_ray.png), displayed narrow
# (low zoom_y) and tinted white-blue, letting one resource serve two different effects.
impact_at = 0.80       # brave_bird.ogg peaks here
lunge_start = 0.72     # lunge peaks 0.095s after the impact
streak_count = 8
particle_z = 600
body_y = -32
streak_tone = [0.78, 0.92, 1, 1]

# --- 1: speed streaks around the user ---
streaks = streak_count.times.map { |i| "bb_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.18])
end

streak_offsets = [-46, 32, -18, 50, -34, 14, -52, 26]

streak_animations = streaks.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, streak_tone),
    ya.wait(0.16 + i * 0.055),
    ya.particle_on_sprite_command(s, :user, 0, body_y + streak_offsets[i] / 2),
    ya.send_command_to(s, :opacity=, 210),
    ya.parallel(
      ya.move_particle_on_sprite(0.3, s, :user, 40, body_y + streak_offsets[i] / 2,
                                 -70, body_y + streak_offsets[i] / 2),
      ya.scalar(0.3, s, :zoom_x=, 0.5, 1.1),
      ya.opacity_change(0.3, s, 210, 0)
    ),
    ya.dispose_sprite(s)
  )
end

# --- 2: the impact ---
create_star = ya.create_sprite(:viewport, 'bb_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])
star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('bb_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.13, 'bb_star', :target, 0, 1.4, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.13, 'bb_star', 0, 16)   # rotation() takes degrees
  ),
  ya.parallel(
    ya.particle_zoom(0.3, 'bb_star', :target, 1.4, 1.7),
    ya.opacity_change(0.3, 'bb_star', 255, 0)
  ),
  ya.dispose_sprite('bb_star')
)

animation_target = ya.player(
  create_star,
  ya.resolved(
    ya.parallel(
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -18, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.45, radius: 66,
                      tone: [0.8, 0.92, 1])
    )
  )
)

animation_user = ya.player(
  ya.parallel(*create_streaks),
  ya.resolved(
    ya.se_play('moves/brave_bird'),
    ya.parallel(
      *streak_animations,
      ya.player(ya.wait(0.12), ya.compress(0.5, :user, -0.07, 0.09, iteration: 2)),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 24, -12)),
      # Must start after user_lunge ends (lunge_start + 0.35s): ShakeAnimation records the
      # sprite's position on its first update and restores it when done, so starting it while
      # the lunge is still in flight would bake in the lunge's mid-flight offset. Two animations
      # writing the position of the same sprite must never overlap.
      ya.player(ya.wait(lunge_start + 0.4), ya.sprite_shake(0.45, :user, 7, 15)),
      ya.player(ya.wait(lunge_start + 0.4), ya.compress(0.3, :user, 0.12, -0.14)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(7, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:brave_bird, :first_use, animation_user, animation_target)
