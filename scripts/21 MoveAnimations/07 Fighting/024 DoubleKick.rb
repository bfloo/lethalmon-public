ya = Yuki::Animation
# Double Kick — a foot print appears directly on the target for each hit, with an impact star and
# a screen shake. No leg sprite: the foot doesn't travel from the user, it pops in oversized and
# shrinks to resting size on impact.
#
# The two hit timings come from the SE (double_kick.ogg has two distinct bursts, at 0.00-0.30s and
# 0.60-0.90s): both the sound and the animation strike twice, in sync.
hits = [0.10, 0.65]
particle_z = 600
body_y = -26           # lower than usual: a kick lands on the legs
hit_tone = [1, 0.62, 0.22]

# Unlike a crushing punch, the foot only zooms down to resting size on impact, with no overshoot
# below it — the shrink itself sells the hit.
kick_z = particle_z + 10
kick_zoom_in = 3.4     # arrives oversized
kick_zoom = 1.15       # resting size, reached on impact

create_stars = hits.each_index.map do |i|
  next ya.create_sprite(:viewport, "dk_star_#{i}", Sprite, nil,
                        [:load, 'moves/comic_burst', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

create_kicks = hits.each_index.map do |i|
  next ya.create_sprite(:viewport, "dk_foot_#{i}", Sprite, nil,
                        [:load, 'moves/double_kick', :animation],
                        [:zoom=, 0], [:z=, kick_z], [:set_origin, 15, 19])
end

# The second hit lands higher and stronger: the combo builds up intensity.
hit_offsets = [[-8, 6], [10, -8]]
hit_zooms = [0.95, 1.2]

kick_animations = hits.map.with_index do |at, i|
  name = "dk_foot_#{i}"
  next ya.player(
    ya.wait(at - 0.05),
    ya.particle_on_sprite_command(name, :target, hit_offsets[i][0], body_y + hit_offsets[i][1]),
    # Oversized to resting size in 0.05s: the foot snaps onto the target.
    ya.particle_zoom(0.05, name, :target, kick_zoom_in, kick_zoom),
    # Holds briefly, then fades without changing size.
    ya.wait(0.1),
    ya.opacity_change(0.16, name, 255, 0),
    ya.dispose_sprite(name)
  )
end

star_animations = hits.map.with_index do |at, i|
  name = "dk_star_#{i}"
  next ya.player(
    ya.wait(at),
    ya.particle_on_sprite_command(name, :target, hit_offsets[i][0], body_y + hit_offsets[i][1]),
    ya.send_command_to(name, :opacity=, 255),
    ya.parallel(
      ya.particle_zoom(0.1, name, :target, 0, hit_zooms[i], distortion: :SQUARE010_DISTORTION),
      # rotation() is in degrees. Opposite direction on each hit so the two stars don't look
      # identical.
      ya.rotation(0.1, name, 0, i.zero? ? 14 : -14)
    ),
    ya.parallel(
      ya.particle_zoom(0.22, name, :target, hit_zooms[i], hit_zooms[i] * 1.3),
      ya.opacity_change(0.22, name, 255, 0)
    ),
    ya.dispose_sprite(name)
  )
end

# prefix: is required on both impact bursts, otherwise their sprite names collide in the
# resolver. The shakes are split per hit, each starting with its own lunge: two animations
# writing the same sprite's position must never overlap.
animation_target = ya.player(
  ya.parallel(*create_stars, *create_kicks),
  ya.resolved(
    ya.parallel(
      *kick_animations,
      *star_animations,
      *hits.map { |at| ya.player(ya.wait(at), ya.target_lunge(0.2, -10, 4)) },
      *hits.map { |at| ya.player(ya.wait(at), ya.sprite_shake(0.28, :target, 6, 15)) },
      *hits.map.with_index do |at, i|
        ya.impact_burst(:target, delay: at, count: 12, duration: 0.35, radius: 46,
                        tone: hit_tone, prefix: "dk_hit_#{i}")
      end
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/double_kick'),
    ya.parallel(
      *hits.map { |at| ya.player(ya.wait(at - 0.06), ya.user_lunge(0.28, 20, -10)) },
      # step is the duration of a single oscillation, not the whole shake.
      *hits.map { |at| ya.player(ya.wait(at), ya.battle_screen_shake(3, 0.06, 3)) }
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:double_kick, :first_use, animation_user, animation_target)
