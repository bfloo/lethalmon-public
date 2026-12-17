ya = Yuki::Animation
# Flash — a burst of white light from the user, in straight rays, so bright it washes out the
# scene. The target receives no particle of its own, only a recoil flinch: the light stays on
# the user's side, the target is simply blinded.
#
# The flash is instantaneous: the halo reaches near-full size in 0.08s, then spends the rest of
# the duration fading out. The background is dimmed in sync with the burst so the white halo
# reads against a darker scene, then explicitly reset to dim=0 once the fade completes.
flash_at = 0.12
particle_z = 600
body_y = -30

# --- halo, user side ---
create_halo = ya.create_sprite(:viewport, 'fl_halo', Sprite, nil,
                               [:load, 'Circle-blurry-M-2', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 16, 16])

halo_animation = ya.player(
  ya.wait(flash_at),
  ya.particle_on_sprite_command('fl_halo', :user, 0, body_y),
  ya.send_command_to('fl_halo', :opacity=, 255),
  ya.particle_zoom(0.08, 'fl_halo', :user, 0, 6.5, distortion: :SQUARE010_DISTORTION),
  ya.parallel(
    ya.particle_zoom(0.75, 'fl_halo', :user, 6.5, 8.5),
    ya.opacity_change(0.75, 'fl_halo', 255, 0)
  ),
  ya.dispose_sprite('fl_halo')
)

animation_user = ya.player(
  create_halo,
  ya.resolved(
    ya.se_play('moves/flash'),
    ya.parallel(
      halo_animation,
      # Two rings of straight rays, one tight and one wide, so the burst has depth. `prefix:` is
      # required whenever more than one impact_ring runs at once, to keep their sprites distinct.
      ya.impact_ring(:user, delay: flash_at, count: 14, duration: 0.45, radius: 86,
                     offset_y: body_y, zoom: 1.1, tone: [1, 1, 0.92], z: particle_z,
                     prefix: 'fl_ray_a'),
      ya.impact_ring(:user, delay: flash_at + 0.08, count: 10, duration: 0.55, radius: 120,
                     offset_y: body_y, zoom: 0.85, tone: [1, 1, 0.8], z: particle_z,
                     prefix: 'fl_ray_b'),
      ya.player(ya.wait(flash_at), ya.compress(0.3, :user, 0.1, 0.08)),
      # A white flash reads by contrast: dimming the background is what keeps the halo from
      # washing out against a light scene. Follows the sound's profile — instant with the burst,
      # then a slow return during the fade.
      ya.player(
        ya.wait(flash_at),
        ya.background_dim(0.12, 0, 0.6),
        ya.wait(0.25),
        ya.background_dim(0.75, 0.6, 0),
        ya.send_command_to(:background, :dim=, 0)
      )
    )
  )
)

# Target recoils and flinches; both effects must start at the same instant since two animations
# writing a sprite's position must never run out of sync with each other.
animation_target = ya.player(
  ya.resolved(
    ya.parallel(
      ya.player(ya.wait(flash_at + 0.06), ya.sprite_shake(0.4, :target, 5, 12)),
      ya.player(ya.wait(flash_at + 0.06), ya.compress(0.18, :target, -0.08, 0.06, iteration: 2))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:flash, :first_use, animation_user, animation_target)
