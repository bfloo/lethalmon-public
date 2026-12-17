ya = Yuki::Animation
# Hammer Arm — a mace-like blow: no new art, just a dust cloud (Circle-blurry-M-2 enlarged),
# speed lines (a flattened hyper_beam_ray), and a comic_burst impact star. The dust cloud
# expands outward instead of shrinking like a typical particle, which reads as weight rather
# than a spark.
#
# The arm sprite is anchored at its right edge (the shoulder), not its center, so it swings in
# an arc as it rotates — an origin at the center would spin it in place instead. It is drawn at
# native resolution with zoom left at 1.0: when resizing source art to fix its on-screen size,
# only the anchor position should be adjusted afterward, never a compensating zoom.
#
# hammer_arm.ogg peaks at 0.30s with no windup; the visible impact lands at 0.32s.
impact_at = 0.32
lunge_start = 0.26
particle_z = 600
body_y = -30

# --- Dust cloud ---
dust_count = 10
dust = dust_count.times.map { |i| "ha_dust_#{i}".freeze }
create_dust = dust.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z - 5], [:set_origin, 16, 16])
end

dust_animations = dust.map.with_index do |s, i|
  angle = i * 2 * Math::PI / dust_count
  to_x = (62 * Math.cos(angle)).round
  to_y = body_y + (34 * Math.sin(angle)).round
  next ya.player(
    ya.tone_animation(0, s, [0.92, 0.9, 0.86, 1]),
    ya.wait(impact_at + i * 0.015),
    ya.particle_on_sprite_command(s, :target, 0, body_y),
    ya.send_command_to(s, :zoom=, 0.5),
    ya.send_command_to(s, :opacity=, 175),
    ya.parallel(
      ya.move_particle_on_sprite(0.5, s, :target, 0, body_y, to_x, to_y),
      ya.scalar(0.5, s, :zoom=, 0.5, 2.6),
      ya.player(ya.wait(0.2), ya.opacity_change(0.3, s, 175, 0))
    ),
    ya.dispose_sprite(s)
  )
end

# --- Speed lines radiating from the impact point ---
streak_count = 8
streaks = streak_count.times.map { |i| "ha_streak_#{i}".freeze }
create_streaks = streaks.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/hyper_beam_ray', :animation],
                        [:set_rect, 0, 0, 128, 56], [:opacity=, 0], [:z=, particle_z],
                        [:set_origin, 64, 28], [:zoom_y=, 0.1])
end

streak_animations = streaks.map.with_index do |s, i|
  # Each line takes its own angle, and the sprite is rotated to face it, producing a star of
  # lines rather than eight parallel bars.
  degrees = i * 360 / streak_count
  angle = degrees * Math::PI / 180
  from_x = (26 * Math.cos(angle)).round
  from_y = body_y - (16 * Math.sin(angle)).round
  to_x = (128 * Math.cos(angle)).round
  to_y = body_y - (74 * Math.sin(angle)).round
  next ya.player(
    ya.tone_animation(0, s, [1, 1, 1, 1]),
    ya.send_command_to(s, :angle=, degrees),
    ya.wait(impact_at + 0.02),
    ya.send_command_to(s, :opacity=, 205),
    ya.parallel(
      ya.move_particle_on_sprite(0.3, s, :target, from_x, from_y, to_x, to_y),
      ya.scalar(0.3, s, :zoom_x=, 0.35, 1.1),
      ya.opacity_change(0.3, s, 205, 0)
    ),
    ya.dispose_sprite(s)
  )
end

# --- The arm swings down ---
arm_z = particle_z + 10
create_arm = ya.create_sprite(:viewport, 'ha_arm', Sprite, nil,
                              [:load, 'moves/hammer_arm', :animation],
                              [:opacity=, 0], [:z=, arm_z], [:set_origin, 32, 9],
                              [:angle=, -72], [:zoom=, 1.0])

arm_animation = ya.player(
  ya.wait(impact_at - 0.22),
  ya.send_command_to('ha_arm', :opacity=, 255),
  # Raised above the target, then brought down onto it. Both anchors are offset from the
  # shoulder so the fist — not the shoulder — traces the arc and lands on the target's body.
  ya.parallel(
    ya.move_particle_on_sprite(0.22, 'ha_arm', :target, 44, body_y - 52, 32, body_y - 7),
    ya.rotation(0.22, 'ha_arm', -72, 12)
  ),
  ya.wait(0.1),
  ya.opacity_change(0.2, 'ha_arm', 255, 0),
  ya.dispose_sprite('ha_arm')
)

create_star = ya.create_sprite(:viewport, 'ha_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])
star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('ha_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.12, 'ha_star', :target, 0, 1.35, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.12, 'ha_star', 0, -14)
  ),
  ya.parallel(
    ya.particle_zoom(0.28, 'ha_star', :target, 1.35, 1.6),
    ya.opacity_change(0.28, 'ha_star', 255, 0)
  ),
  ya.dispose_sprite('ha_star')
)

animation_target = ya.player(
  ya.parallel(*create_dust, *create_streaks, create_star, create_arm),
  ya.resolved(
    ya.parallel(
      arm_animation,
      *dust_animations,
      *streak_animations,
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -17, 9)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.player(ya.wait(impact_at), ya.compress(0.18, :target, 0.16, -0.2, iteration: 2))
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/hammer_arm'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(7, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:hammer_arm, :first_use, animation_user, animation_target)
