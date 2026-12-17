ya = Yuki::Animation
# Stomping Tantrum — the user stamps the ground three times in anger: white and yellow bursts at
# ground level, with dust. It's the repeated stomps that make the attack, not a single impact.
#
# stomping_tantrum.ogg swells in three waves (0.25-0.75s, peaking at 1.25s, then 2.00-2.25s): the
# three stomps are timed off those peaks.
hits = [0.30, 1.20, 2.05]
particle_z = 600
ground_y = 4           # bursts start at ground level, not on the body: this is a ground stomp
dust_tone = [0.95, 0.88, 0.6]

create_stars = hits.each_index.map do |i|
  next ya.create_sprite(:viewport, "st_star_#{i}", Sprite, nil,
                        [:load, 'moves/comic_burst', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

# Each stomp lands a bit off from the last one and hits harder: the anger builds up.
hit_x = [-14, 16, 0]
hit_zoom = [1.0, 1.15, 1.45]

star_animations = hits.map.with_index do |at, i|
  name = "st_star_#{i}"
  next ya.player(
    ya.wait(at),
    ya.particle_on_sprite_command(name, :target, hit_x[i], ground_y),
    ya.send_command_to(name, :opacity=, 255),
    ya.parallel(
      ya.particle_zoom(0.1, name, :target, 0, hit_zoom[i], distortion: :SQUARE010_DISTORTION),
      # rotation() takes degrees.
      ya.rotation(0.1, name, 0, i.even? ? 13 : -13)
    ),
    ya.parallel(
      ya.particle_zoom(0.24, name, :target, hit_zoom[i], hit_zoom[i] * 1.3),
      ya.opacity_change(0.24, name, 255, 0)
    ),
    ya.dispose_sprite(name)
  )
end

# prefix: is required on the six particle families below so sprite names don't collide between
# stomps. Each stomp's lunge and shake start at the same instant, never carrying over into the
# next stomp's own position writes.
animation_target = ya.player(
  ya.parallel(*create_stars),
  ya.resolved(
    ya.parallel(
      *star_animations,
      *hits.map { |at| ya.player(ya.wait(at), ya.target_lunge(0.22, -10, 5)) },
      *hits.map { |at| ya.player(ya.wait(at), ya.sprite_shake(0.3, :target, 7, 15)) },
      # Dust rings on the ground, widening from one stomp to the next.
      *hits.map.with_index do |at, i|
        ya.impact_ring(:target, delay: at, count: 10, duration: 0.4, radius: 42 + i * 14,
                       offset_y: ground_y, zoom: 0.75, tone: dust_tone, z: particle_z,
                       prefix: "st_ring_#{i}")
      end,
      *hits.map.with_index do |at, i|
        ya.impact_burst(:target, delay: at, count: 12 + i * 2, duration: 0.4, radius: 48 + i * 10,
                        tone: dust_tone, prefix: "st_dust_#{i}")
      end
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/stomping_tantrum'),
    ya.parallel(
      # The user slams into the ground on each stomp: a > 0, b < 0.
      # compress() runs for duration x iteration: 0.11 x 2 = 0.22s per stomp.
      *hits.map { |at| ya.player(ya.wait(at - 0.08), ya.compress(0.11, :user, 0.12, -0.14, iteration: 2)) },
      # Screen shake grows with each stomp: 3, then 4, then 5. step is in seconds.
      *hits.map.with_index { |at, i| ya.player(ya.wait(at), ya.battle_screen_shake(4, 0.07, 3 + i)) }
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:stomping_tantrum, :first_use, animation_user, animation_target)
