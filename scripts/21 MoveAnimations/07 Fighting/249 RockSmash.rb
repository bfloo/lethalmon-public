ya = Yuki::Animation
# Rock Smash — reuses the Mega Punch fist, scaled down for this move's lower power, with a
# brown debris burst that stays low to the ground instead of at body height.
#
# rock_smash.ogg peaks sharply at 0.15s with no windup; the visible impact lands at 0.18s.
impact_at = 0.18
lunge_start = 0.11
fist_zoom = 2.0
particle_z = 600
body_y = -28
rock_tone = [0.72, 0.48, 0.26]  # earthy brown for the rock debris

create_fist = ya.create_sprite(:viewport, 'rs_fist', Sprite, nil,
                               [:load, 'moves/mega_punch_fist', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 12, 9])
create_star = ya.create_sprite(:viewport, 'rs_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])

fist_animation = ya.player(
  ya.wait(0.04),
  ya.particle_on_sprite_command('rs_fist', :user, 0, body_y),
  ya.particle_zoom(0.05, 'rs_fist', :user, 0, fist_zoom),
  ya.parallel(
    ya.particle_move_to_sprite_offset(0.09, 'rs_fist', :user, :target, 0, body_y),
    ya.particle_zoom(0.09, 'rs_fist', :user, fist_zoom, fist_zoom * 1.2,
                     distortion: :SQUARE010_DISTORTION)
  ),
  ya.parallel(
    ya.particle_zoom(0.16, 'rs_fist', :target, fist_zoom * 1.2, fist_zoom * 0.85),
    ya.opacity_change(0.16, 'rs_fist', 255, 0)
  ),
  ya.dispose_sprite('rs_fist')
)

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('rs_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.12, 'rs_star', :target, 0, 1.1, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.12, 'rs_star', 0, 13)
  ),
  ya.parallel(
    ya.particle_zoom(0.26, 'rs_star', :target, 1.1, 1.35),
    ya.opacity_change(0.26, 'rs_star', 255, 0)
  ),
  ya.dispose_sprite('rs_star')
)

animation_target = ya.player(
  ya.parallel(create_fist, create_star),
  ya.resolved(
    ya.parallel(
      fist_animation,
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.24, -12, 5)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.4, :target, 7, 15)),
      # Debris burst plus a ground-level ring (offset_y near zero) for the rock breaking
      # underfoot. prefix is required since both effects belong to the same particle family.
      ya.impact_burst(:target, delay: impact_at, count: 16, duration: 0.45, radius: 56,
                      tone: rock_tone, prefix: 'rs_debris'),
      ya.impact_ring(:target, delay: impact_at + 0.03, count: 10, duration: 0.4, radius: 42,
                     offset_y: -4, zoom: 0.8, tone: rock_tone, z: particle_z, prefix: 'rs_ground')
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/rock_smash'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(4, 0.07, 3))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:rock_smash, :first_use, animation_user, animation_target)
