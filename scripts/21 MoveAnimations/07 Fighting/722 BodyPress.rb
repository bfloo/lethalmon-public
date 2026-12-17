ya = Yuki::Animation
# Body Press — the user slams down with its full weight onto the target, using its Defense as the
# attacking stat.
#
# There is no dedicated sound resource: it reuses stomp.ogg, the shared se: pattern already used
# by Fury Cutter, Muddy Water and Dream Eater. That clip peaks at 0 s with no windup, so the
# visible impact lands very early relative to the other Fighting-type moves.
impact_at = 0.26
lunge_start = 0.20
particle_z = 600
body_y = -28

create_star = ya.create_sprite(:viewport, 'bp_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z], [:set_origin, 32, 32])

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('bp_star', :target, 0, body_y),
  ya.send_command_to('bp_star', :opacity=, 255),
  ya.parallel(
    ya.particle_zoom(0.11, 'bp_star', :target, 0, 1.5, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.11, 'bp_star', 0, -15)   # rotation() takes degrees
  ),
  ya.parallel(
    ya.particle_zoom(0.3, 'bp_star', :target, 1.5, 1.85),
    ya.opacity_change(0.3, 'bp_star', 255, 0)
  ),
  ya.dispose_sprite('bp_star')
)

animation_target = ya.player(
  create_star,
  ya.resolved(
    ya.parallel(
      star_animation,
      # Position animations on the same sprite must not start at overlapping times.
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -16, 10)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      # The target flattens into the ground: same compress settings as Body Slam, Stomp and Grass Knot.
      ya.player(ya.wait(impact_at), ya.compress(0.17, :target, 0.2, -0.24, iteration: 2)),
      ya.impact_ring(:target, delay: impact_at, count: 12, duration: 0.42, radius: 56,
                     offset_y: 4, zoom: 0.8, tone: [0.92, 0.88, 0.72], z: particle_z,
                     prefix: 'bp_dust'),
      ya.impact_burst(:target, delay: impact_at, count: 18, duration: 0.45, radius: 62,
                      tone: [1, 0.9, 0.62], prefix: 'bp_hit')
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/stomp'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # The user drops its own weight just before impact.
      ya.player(ya.wait(impact_at - 0.06), ya.compress(0.16, :user, 0.14, -0.16, iteration: 2)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(7, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:body_press, :first_use, animation_user, animation_target)
