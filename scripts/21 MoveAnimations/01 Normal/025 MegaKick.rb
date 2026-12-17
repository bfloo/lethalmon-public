ya = Yuki::Animation
# Mega Kick — a large orange-red burst with a dark core hits the target, no kick sprite drawn: the
# reference shows no visible object either, the burst alone carries the effect. Mega Kick is Mega
# Punch's stronger cousin (120 power vs 80).
#
# Reuses giga_impact_burst.png at a smaller scale rather than a dedicated sprite: same family of
# effect (a burst of hot rays), just less intense, since Mega Kick's burst shape doesn't need to
# iterate independently of Giga Impact's, only its size.
#
# mega_kick.ogg lasts 1.32s and peaks at 0.25s: a sharp hit with no wind-up. The visible impact is
# placed at 0.28s, and user_lunge starts at 0.22s to peak at 0.395s, 0.115s after.
impact_at = 0.28
lunge_start = 0.22
particle_z = 600
body_y = -30

create_burst = ya.create_sprite(:viewport, 'mk_burst', Sprite, nil,
                                [:load, 'moves/giga_impact_burst', :animation],
                                [:zoom=, 0], [:opacity=, 0], [:z=, particle_z],
                                [:set_origin, 48, 48])

burst_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('mk_burst', :target, 0, body_y),
  ya.send_command_to('mk_burst', :opacity=, 255),
  ya.parallel(
    # 1.15 vs Giga Impact's 1.45: Mega Kick hits hard but doesn't fill the whole screen.
    ya.particle_zoom(0.16, 'mk_burst', :target, 0, 1.15, distortion: :SQUARE010_DISTORTION),
    # ya.rotation is in DEGREES (Water Shuriken uses 1080 for three full turns).
    ya.rotation(0.16, 'mk_burst', 0, -16)
  ),
  ya.parallel(
    ya.particle_zoom(0.3, 'mk_burst', :target, 1.15, 1.4),
    ya.opacity_change(0.3, 'mk_burst', 255, 0)
  ),
  ya.dispose_sprite('mk_burst')
)

animation_target = ya.player(
  create_burst,
  ya.resolved(
    ya.parallel(
      burst_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.28, -17, 7)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.45, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.45, radius: 66,
                      tone: [1, 0.7, 0.25])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/mega_kick'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # Amplitude 5, like Final Gambit, rather than Mega Punch's 4: 120 power vs 80.
      # step is the duration of ONE oscillation in seconds, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(6, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:mega_kick, :first_use, animation_user, animation_target)
