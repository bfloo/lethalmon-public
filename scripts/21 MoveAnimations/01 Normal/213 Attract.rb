ya = Yuki::Animation
# Attract — red hearts rise around the target, mixed with magenta sparkles.
#
# Hearts are staggered so their density peaks together with the SE.
heart_count = 7
heart_start = 0.15
heart_step = 0.12
heart_rise = 0.95
particle_z = 600
body_y = -34

hearts = heart_count.times.map { |i| "at_heart_#{i}".freeze }
create_hearts = hearts.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'moves/attract_heart', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 20, 20])
end

# Each heart has its own lane, height and size so they don't read as one drawing repeated in a line.
heart_x = [0, -30, 28, -16, 20, -36, 34]
heart_top = [-88, -76, -80, -94, -72, -66, -84]
heart_zoom = [1.0, 0.75, 0.8, 0.65, 0.9, 0.6, 0.7]

heart_animations = hearts.map.with_index do |s, i|
  next ya.player(
    ya.wait(heart_start + i * heart_step),
    ya.particle_on_sprite_command(s, :target, heart_x[i], body_y),
    ya.particle_zoom(0.14, s, :target, 0, heart_zoom[i], distortion: :SQUARE010_DISTORTION),
    ya.parallel(
      # move_particle_on_sprite, not scalar_offset: the latter adds delta * time to the current
      # value every frame, so used alone it accumulates without bound and the sprite flies off
      # screen almost immediately. It only belongs alongside code that resets the position each
      # frame, which is how it curves trajectories in drain moves, Fling and Thief. Here the
      # destination is computed directly, sideways sway included.
      ya.move_particle_on_sprite(heart_rise, s, :target, heart_x[i], body_y,
                                 heart_x[i] + (i.even? ? 12 : -12), heart_top[i]),
      ya.player(ya.wait(heart_rise * 0.55), ya.opacity_change(heart_rise * 0.45, s, 255, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(*create_hearts),
  ya.resolved(
    ya.parallel(
      *heart_animations,
      # Magenta sparkles around the target.
      ya.impact_ring(:target, delay: 0.3, count: 10, duration: 0.6, radius: 50, offset_y: body_y,
                     zoom: 0.7, tone: [1, 0.42, 0.78], z: particle_z, prefix: 'at_spark'),
      # The target sways, charmed: a soft, sustained horizontal compression.
      # iteration: multiplies the total duration (compress plays N animations of time_to_process
      # back to back), so 0.27 * 3 = 0.81s is the actual intended length here.
      ya.player(ya.wait(0.35), ya.compress(0.27, :target, -0.06, 0.05, iteration: 3))
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/attract'),
    ya.player(ya.wait(0.1), ya.compress(0.4, :user, 0.07, -0.05, iteration: 2))
  )
)

Battle::MoveAnimation.register_specific_animation(:attract, :first_use, animation_user, animation_target)
