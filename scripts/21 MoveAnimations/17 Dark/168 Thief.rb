ya = Yuki::Animation
# Thief — a punch on the target surrounded by dark smoke puffs, then a stolen item flies back
# from the target to the user.
#
# The stolen-item flow is the one element that runs opposite to the rest of the animation: it
# travels target -> user, registered on the target side, the same pattern used for Draining
# Kiss's heal flow. Without it, Thief would just be a dark Mega Punch.
impact_at = 0.22
lunge_start = 0.14     # timed on the audio peak (0.20s), lunge peaks 0.095s after
steal_at = 0.34        # the theft starts right after the hit, never before
steal_travel = 0.34
particle_z = 600
body_y = -30
smoke_tone = [0.28, 0.24, 0.38]  # very dark purple

create_fist = ya.create_sprite(:viewport, 'th_fist', Sprite, nil,
                               [:load, 'moves/mega_punch_fist', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 12, 9])
create_loot = ya.create_sprite(:viewport, 'th_loot', Sprite, nil,
                               [:load, 'circle_particle', :animation],
                               [:zoom=, 0], [:z=, particle_z + 12], [:set_origin, 8, 8])

fist_animation = ya.player(
  ya.wait(0.06),
  ya.particle_on_sprite_command('th_fist', :user, 0, body_y),
  ya.particle_zoom(0.05, 'th_fist', :user, 0, 2.2),
  ya.parallel(
    ya.particle_move_to_sprite_offset(0.11, 'th_fist', :user, :target, 0, body_y),
    ya.particle_zoom(0.11, 'th_fist', :user, 2.2, 2.6, distortion: :SQUARE010_DISTORTION)
  ),
  ya.parallel(
    ya.particle_zoom(0.18, 'th_fist', :target, 2.6, 1.9),
    ya.opacity_change(0.18, 'th_fist', 255, 0)
  ),
  ya.dispose_sprite('th_fist')
)

loot_animation = ya.player(
  ya.wait(steal_at),
  ya.particle_on_sprite_command('th_loot', :target, 0, body_y),
  ya.particle_zoom(0.06, 'th_loot', :target, 0, 1.3),
  ya.parallel(
    # In ya.parallel, the first argument plays last: the neutral wait must outlast the movement,
    # which itself must run before the scalar_offset that curves it, or the arc flattens out.
    ya.wait(steal_travel),
    ya.particle_move_to_sprite_offset(steal_travel, 'th_loot', :target, :user, 0, body_y),
    ya.scalar_offset(steal_travel, 'th_loot', :y, :y=, body_y, -34,
                     distortion: :SQUARE010_DISTORTION)
  ),
  ya.parallel(
    ya.particle_zoom(0.12, 'th_loot', :user, 1.3, 0),
    ya.opacity_change(0.12, 'th_loot', 255, 0)
  ),
  ya.dispose_sprite('th_loot')
)

animation_target = ya.player(
  ya.parallel(create_fist, create_loot),
  ya.resolved(
    ya.parallel(
      fist_animation,
      loot_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.24, -13, 5)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.36, :target, 6, 15)),
      # Slow and wide: this reads as smoke, not sparks.
      ya.impact_burst(:target, delay: impact_at, count: 14, duration: 0.55, radius: 52,
                      tone: smoke_tone)
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/thief'),
    ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11))
  )
)

Battle::MoveAnimation.register_specific_animation(:thief, :first_use, animation_user, animation_target)
