ya = Yuki::Animation
# Thrash — rage attack that lands three hits in a single use, each with its own impact and lunge:
# the engine only plays one animation per move use, so the repetition has to live inside it rather
# than across turns.
#
# thrash.ogg is a continuous rumble, not a series of strikes, so it gives no cue for individual hit
# timing — hits are spread evenly across its duration instead, and each lunge is timed to its own
# visible impact.
#
# Each of the three impact bursts needs its own `prefix:`, otherwise their sprite names collide in
# the resolver.
hits = [0.16, 0.56, 0.96]
particle_z = 600
body_y = -30
rage_tone = [1, 0.28, 0.22]

create_stars = hits.each_index.map do |i|
  next ya.create_sprite(:viewport, "th_star_#{i}", Sprite, nil,
                        [:load, 'moves/comic_burst', :animation],
                        [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])
end

# Hit position and star size vary per hit so the three impacts don't read as identical repeats.
hit_offsets = [[-16, -12], [18, -6], [0, 10]]
hit_zooms = [0.9, 1.05, 1.35]

star_animations = hits.map.with_index do |at, i|
  name = "th_star_#{i}"
  next ya.player(
    ya.wait(at),
    ya.particle_on_sprite_command(name, :target, hit_offsets[i][0], body_y + hit_offsets[i][1]),
    ya.send_command_to(name, :opacity=, 255),
    ya.parallel(
      ya.particle_zoom(0.11, name, :target, 0, hit_zooms[i], distortion: :SQUARE010_DISTORTION),
      # rotation() takes degrees; alternating sign per hit avoids the same spin each time.
      ya.rotation(0.11, name, 0, i.even? ? 14 : -14)
    ),
    ya.parallel(
      ya.particle_zoom(0.22, name, :target, hit_zooms[i], hit_zooms[i] * 1.25),
      ya.opacity_change(0.22, name, 255, 0)
    ),
    ya.dispose_sprite(name)
  )
end

animation_target = ya.player(
  ya.parallel(*create_stars),
  ya.resolved(
    ya.parallel(
      *star_animations,
      *hits.map { |at| ya.player(ya.wait(at), ya.target_lunge(0.2, -11, 4)) },
      # Three short shakes, each starting exactly with its lunge, rather than one continuous shake:
      # ShakeAnimation and LungeAnimation both write position and record their origin at start, so
      # if one starts after the other has already moved the sprite, it bakes in that offset as its
      # new origin. Two animations writing the same sprite's position must never start at
      # overlapping times; starting together is safe.
      *hits.map { |at| ya.player(ya.wait(at), ya.sprite_shake(0.3, :target, 7, 15)) },
      *hits.map.with_index do |at, i|
        ya.impact_burst(:target, delay: at, count: 12, duration: 0.35, radius: 50,
                        tone: rage_tone, prefix: "th_hit_#{i}")
      end
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/thrash'),
    ya.parallel(
      *hits.map { |at| ya.player(ya.wait(at - 0.06), ya.user_lunge(0.3, 20, -10)) },
      # Same reasoning as the target side: three short shakes matched to each lunge instead of one
      # continuous shake spanning them.
      *hits.map { |at| ya.player(ya.wait(at - 0.06), ya.sprite_shake(0.28, :user, 6, 10)) },
      # step is the duration of a single oscillation, not the whole shake.
      *hits.map { |at| ya.player(ya.wait(at), ya.battle_screen_shake(3, 0.07, 4)) }
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:thrash, :first_use, animation_user, animation_target)
