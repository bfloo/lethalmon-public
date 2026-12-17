ya = Yuki::Animation
# Work Up — a red-orange rage aura bursts around the user, streaked with rising wisps.
#
# The wisps stretch Circle-blurry-M-2 rather than the hyper_beam_ray tube: a hard-edged cylinder
# stood on end reads as a pencil stroke rather than a wisp of energy. Their motion goes through
# move_particle_on_sprite rather than a bare scalar offset, which would accumulate and drift the
# wisps off-screen.
#
# work_up.ogg peaks at 0.25s then decays, so the aura is at full strength almost immediately.
peak_at = 0.25
wisp_count = 10
particle_z = 600
rage_tone = [1, 0.34, 0.2, 1]

wisps = wisp_count.times.map { |i| "wu_wisp_#{i}".freeze }
create_wisps = wisps.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 16, 16])
end

wisp_x = [0, -30, 28, -16, 20, -36, 34, -22, 14, -8]
wisp_wide = [1.6, 1.2, 1.3, 1.0, 1.4, 0.9, 1.1, 1.05, 1.5, 1.25]
wisp_tall = [1.9, 1.4, 1.6, 1.1, 1.7, 1.0, 1.3, 1.2, 1.8, 1.45]
wisp_rise = [-36, -24, -30, -18, -32, -16, -22, -20, -34, -26]

wisp_animations = wisps.map.with_index do |s, i|
  next ya.player(
    ya.tone_animation(0, s, rage_tone),
    ya.wait(0.06 + i * 0.07),
    ya.particle_on_sprite_command(s, :user, wisp_x[i], 2),
    ya.send_command_to(s, :zoom_x=, wisp_wide[i] * 0.5),
    ya.send_command_to(s, :zoom_y=, wisp_tall[i] * 0.4),
    ya.opacity_change(0.16, s, 0, 130),
    ya.parallel(
      ya.scalar(0.7, s, :zoom_y=, wisp_tall[i] * 0.4, wisp_tall[i]),
      ya.scalar(0.7, s, :zoom_x=, wisp_wide[i] * 0.5, wisp_wide[i]),
      ya.move_particle_on_sprite(0.7, s, :user, wisp_x[i], 2, wisp_x[i], wisp_rise[i]),
      ya.player(ya.wait(0.28), ya.opacity_change(0.42, s, 130, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_user = ya.player(
  ya.parallel(*create_wisps),
  ya.resolved(
    ya.se_play('moves/work_up'),
    ya.parallel(
      *wisp_animations,
      # prefix: is required whenever one animation opens several impact rings at once.
      ya.impact_ring(:user, delay: peak_at, count: 12, duration: 0.5, radius: 64, offset_y: -30,
                     zoom: 0.9, tone: [1, 0.4, 0.22], z: particle_z, prefix: 'wu_ring_a'),
      ya.impact_ring(:user, delay: peak_at + 0.3, count: 12, duration: 0.55, radius: 84,
                     offset_y: -30, zoom: 0.75, tone: [1, 0.62, 0.2], z: particle_z,
                     prefix: 'wu_ring_b'),
      # compress runs for duration * iteration, so 0.3 * 3 = 0.9s here.
      ya.player(ya.wait(0.06), ya.compress(0.3, :user, 0.1, 0.08, iteration: 3)),
      ya.player(ya.wait(0.06), ya.sprite_shake(1.1, :user, 6, 10))
    )
  )
)

animation_target = ya.wait(0.1)

Battle::MoveAnimation.register_specific_animation(:work_up, :first_use, animation_user, animation_target)
