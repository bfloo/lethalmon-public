ya = Yuki::Animation
# Last Resort — created without a source sheet, using drawn particles instead.
#
# The user is engulfed in an intense white-gold flash, surrounded by pastel rings that spread
# outward: a last-ditch flare rather than an ordinary strike. Most of the animation plays on the
# user side; the target only receives a late, brief impact.
flash_at = 0.40        # last_resort.ogg peaks here
impact_at = 0.62
lunge_start = 0.52     # lunge peaks 0.075s after the visible impact
particle_z = 600
body_y = -30

# --- 1: the user's halo ---
create_flash = ya.create_sprite(:viewport, 'lr_flash', Sprite, nil,
                                [:load, 'Circle-blurry-M-2', :animation],
                                [:zoom=, 0], [:z=, particle_z - 5], [:set_origin, 16, 16])
flash_animation = ya.player(
  ya.tone_animation(0, 'lr_flash', [1.0, 0.95, 0.68, 1]),
  ya.wait(0.1),
  ya.particle_on_sprite_command('lr_flash', :user, 0, body_y),
  # Slow swell up to the flash, then a sudden burst: the buildup is what sells the flare.
  ya.parallel(
    ya.particle_zoom(flash_at - 0.1, 'lr_flash', :user, 0, 2.6),
    ya.opacity_change(flash_at - 0.1, 'lr_flash', 0, 190)
  ),
  ya.parallel(
    ya.particle_zoom(0.5, 'lr_flash', :user, 2.6, 4.4),
    ya.opacity_change(0.5, 'lr_flash', 190, 0)
  ),
  ya.dispose_sprite('lr_flash')
)

# --- 2: impact on the target ---
create_star = ya.create_sprite(:viewport, 'lr_star', Sprite, nil,
                               [:load, 'moves/giga_impact_burst', :animation],
                               [:zoom=, 0], [:opacity=, 0], [:z=, particle_z],
                               [:set_origin, 48, 48])
star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('lr_star', :target, 0, body_y),
  ya.send_command_to('lr_star', :opacity=, 255),
  ya.parallel(
    ya.particle_zoom(0.15, 'lr_star', :target, 0, 1.3, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.15, 'lr_star', 0, 18)   # degrees, not radians
  ),
  ya.parallel(
    ya.particle_zoom(0.32, 'lr_star', :target, 1.3, 1.6),
    ya.opacity_change(0.32, 'lr_star', 255, 0)
  ),
  ya.dispose_sprite('lr_star')
)

animation_target = ya.player(
  create_star,
  ya.resolved(
    ya.parallel(
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -18, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.45, radius: 68,
                      tone: [1, 0.88, 0.5])
    )
  )
)

animation_user = ya.player(
  create_flash,
  ya.resolved(
    ya.se_play('moves/last_resort'),
    ya.parallel(
      flash_animation,
      # Two staggered rings, hence the required prefix: to keep their sprites distinct.
      ya.impact_ring(:user, delay: 0.18, count: 12, duration: 0.5, radius: 58, offset_y: body_y,
                     zoom: 0.85, tone: [1, 0.86, 0.62], z: particle_z, prefix: 'lr_ring_a'),
      ya.impact_ring(:user, delay: flash_at, count: 14, duration: 0.55, radius: 76,
                     offset_y: body_y, zoom: 1.0, tone: [0.95, 0.8, 1], z: particle_z,
                     prefix: 'lr_ring_b'),
      # The user winds up during the buildup, then lunges.
      ya.player(ya.wait(0.12), ya.compress(0.35, :user, -0.08, 0.1, iteration: 2)),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # Amplitude 5, matching Final Gambit's 140-power tier. step is in seconds, not an intensity
      # factor.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(7, 0.075, 5))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:last_resort, :first_use, animation_user, animation_target)
