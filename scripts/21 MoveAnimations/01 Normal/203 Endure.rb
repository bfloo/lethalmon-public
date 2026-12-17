ya = Yuki::Animation
# Endure — the user braces itself, surrounded by an aura of rising orange flames that build to a
# crescendo timed with the SE's peak.
#
# The aura is built from Circle-blurry-M-2 (stretched, low opacity) rather than a straight-edged
# resource: a sharp-edged sprite reads as a drawn line once held vertical and static, not as a glow.
peak_at = 1.20
flame_count = 9
particle_z = 600
flame_tone = [1, 0.56, 0.14, 1]

flames = flame_count.times.map { |i| "en_wisp_#{i}".freeze }
create_flames = flames.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

flame_x = [0, -28, 26, -14, 18, -34, 32, -20, 12]
# Each wisp has its own width, height and travel distance so the aura reads as irregular.
# zoom_y is capped at 1.8 and the upward travel at -34px so each wisp tops out near the
# battler's head instead of drifting off the top of the viewport.
wisp_wide = [1.5, 1.1, 1.2, 0.9, 1.3, 0.8, 1.0, 0.95, 1.4]
wisp_tall = [1.8, 1.3, 1.5, 1.05, 1.6, 0.95, 1.2, 1.1, 1.7]
wisp_rise = [-34, -22, -28, -16, -30, -14, -20, -18, -32]

flame_animations = flames.map.with_index do |s, i|
  # Staggered start times let the aura thicken toward the sound's peak instead of appearing at once.
  start_at = 0.12 + i * 0.1
  next ya.player(
    ya.tone_animation(0, s, flame_tone),
    ya.wait(start_at),
    ya.particle_on_sprite_command(s, :user, flame_x[i], 2),
    ya.send_command_to(s, :zoom_x=, wisp_wide[i] * 0.5),
    ya.send_command_to(s, :zoom_y=, wisp_tall[i] * 0.4),
    # Low opacity is what reads as an aura rather than a drawn flame.
    ya.opacity_change(0.2, s, 0, 120),
    ya.parallel(
      # The trail is formed by stretching the sprite over time, not by moving a pre-sized one.
      ya.scalar(0.75, s, :zoom_y=, wisp_tall[i] * 0.4, wisp_tall[i]),
      ya.scalar(0.75, s, :zoom_x=, wisp_wide[i] * 0.5, wisp_wide[i]),
      # move_particle_on_sprite, not scalar_offset: the latter adds delta * time to the current
      # value every frame, so used alone it accumulates without bound and the particle flies off
      # screen almost immediately. It only belongs alongside code that resets the position each
      # frame, which is how it curves trajectories in drain moves, Fling and Thief.
      ya.move_particle_on_sprite(0.75, s, :user, flame_x[i], 2, flame_x[i], wisp_rise[i]),
      ya.player(ya.wait(0.3), ya.opacity_change(0.45, s, 120, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_flames),
  ya.resolved(
    ya.se_play('moves/endure'),
    ya.parallel(
      *flame_animations,
      # The user braces and stiffens, intensifying toward the sound's peak.
      ya.player(ya.wait(0.15), ya.compress(peak_at / 3, :user, 0.11, -0.09, iteration: 3)),
      # compress only touches zoom, so the shake can safely start at the same time without both
      # animations fighting over the sprite's position.
      ya.player(ya.wait(0.15), ya.sprite_shake(1.5, :user, 6, 10))
    )
  )
)

animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:endure, :first_use, animation_user, animation_target)
