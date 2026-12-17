ya = Yuki::Animation
# High Horsepower — the user rears up and slams down with its full weight, in a cloud of brown
# dust (95-power physical charge, no resource pack: the dust and the shake are what sell it).
#
# high_horsepower.ogg peaks almost immediately (0.25s) then decays for the rest of the file: the
# hit is IMMEDIATE and the long tail is just settling dust. The visible impact is therefore placed
# at 0.28s, with user_lunge starting at 0.22s to peak 0.115s later.
impact_at = 0.28
lunge_start = 0.22
particle_z = 600
body_y = -30
dust_tone = [0.82, 0.68, 0.44]

create_star = ya.create_sprite(:viewport, 'hh_star', Sprite, nil,
                               [:load, 'moves/giga_impact_burst', :animation],
                               [:zoom=, 0], [:opacity=, 0], [:z=, particle_z],
                               [:set_origin, 48, 48])

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('hh_star', :target, 0, body_y),
  ya.send_command_to('hh_star', :opacity=, 255),
  ya.parallel(
    ya.particle_zoom(0.14, 'hh_star', :target, 0, 1.2, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.14, 'hh_star', 0, 15)   # rotation() takes degrees
  ),
  ya.parallel(
    ya.particle_zoom(0.32, 'hh_star', :target, 1.2, 1.5),
    ya.opacity_change(0.32, 'hh_star', 255, 0)
  ),
  ya.dispose_sprite('hh_star')
)

# Dust cloud spreading along the ground and settling slowly: it fills the screen for the rest of
# the sound's decay.
dust_count = 12
dust = dust_count.times.map { |i| "hh_dust_#{i}".freeze }
create_dust = dust.map do |s|
  next ya.create_sprite(:viewport, s, Sprite, nil, [:load, 'Circle-blurry-M-2', :animation],
                        [:opacity=, 0], [:z=, particle_z - 5], [:set_origin, 16, 16])
end

dust_animations = dust.map.with_index do |s, i|
  angle = i * 2 * Math::PI / dust_count
  to_x = (78 * Math.cos(angle)).round
  # Flattened on y so the dust crawls along the ground instead of rising in a dome.
  to_y = 6 - (24 * Math.sin(angle).abs).round
  next ya.player(
    ya.tone_animation(0, s, dust_tone + [1]),
    ya.wait(impact_at + i * 0.02),
    ya.particle_on_sprite_command(s, :target, 0, 6),
    ya.send_command_to(s, :zoom=, 0.5),
    ya.send_command_to(s, :opacity=, 180),
    ya.parallel(
      ya.move_particle_on_sprite(0.8, s, :target, 0, 6, to_x, to_y),
      ya.scalar(0.8, s, :zoom=, 0.5, 2.8),
      ya.player(ya.wait(0.3), ya.opacity_change(0.5, s, 180, 0))
    ),
    ya.dispose_sprite(s)
  )
end

animation_target = ya.player(
  ya.parallel(create_star, *create_dust),
  ya.resolved(
    ya.parallel(
      star_animation,
      *dust_animations,
      # target_lunge and sprite_shake both write the target's position; they must start together
      # here, since ShakeAnimation would capture the wrong baseline if it began mid-lunge.
      ya.player(ya.wait(impact_at), ya.target_lunge(0.32, -19, 9)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.55, :target, 7, 15)),
      # compress() runs for duration x iteration: 0.16 x 2 = 0.32s here.
      ya.player(ya.wait(impact_at), ya.compress(0.16, :target, 0.18, -0.2, iteration: 2)),
      ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.5, radius: 70,
                      tone: dust_tone)
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/high_horsepower'),
    ya.parallel(
      # The user rears up before charging: compresses vertically, then releases.
      ya.player(ya.wait(0.04), ya.compress(0.08, :user, -0.1, 0.14, iteration: 2)),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 24, -12)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(8, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:high_horsepower, :first_use, animation_user, animation_target)
