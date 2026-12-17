ya = Yuki::Animation
# Mega Punch — a large white fist punches the target, ringed with yellow-green sparks.
#
# The fist sprite (moves/mega_punch_fist.png) is a recolor of the Drain Punch fist, produced by
# generate_particles.rb by whitening it: same silhouette, different tone only.
#
# The fist source art is small (25x19, pixel art): it is scaled up to 2.6x with its origin at its
# center, or it would rotate around its corner instead.
#
# mega_punch.ogg is only 1.32s long and peaks at 0.25s: a sharp hit with no wind-up. The visible
# impact is therefore placed at 0.28s, and user_lunge starts at 0.22s to peak at 0.395s, 0.115s
# after the visible impact.
fist_travel = 0.18
impact_at = 0.28
lunge_start = 0.22
fist_zoom = 2.6
particle_z = 600
body_y = -30

# --- 1 : le poing part du lanceur et percute la cible ---
create_fist = ya.create_sprite(:viewport, 'mp_fist', Sprite, nil,
                               [:load, 'moves/mega_punch_fist', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 12, 9])

fist_animation = ya.player(
  ya.wait(0.10),
  ya.particle_on_sprite_command('mp_fist', :user, 0, body_y),
  ya.particle_zoom(0.06, 'mp_fist', :user, 0, fist_zoom),
  ya.parallel(
    ya.particle_move_to_sprite_offset(fist_travel, 'mp_fist', :user, :target, 0, body_y),
    # Grows on arrival, a bit of cartoon-style perspective exaggeration for weight.
    ya.particle_zoom(fist_travel, 'mp_fist', :user, fist_zoom, fist_zoom * 1.25,
                     distortion: :SQUARE010_DISTORTION)
  ),
  # Squashes on impact then fades out; it doesn't recoil, the target does.
  ya.parallel(
    ya.particle_zoom(0.18, 'mp_fist', :target, fist_zoom * 1.25, fist_zoom * 0.9),
    ya.opacity_change(0.18, 'mp_fist', 255, 0)
  ),
  ya.dispose_sprite('mp_fist')
)

# --- 2: the impact star ---
# comic_burst.png rather than a glow orb: a comic star reads as a solid, contained "boom", while
# an orb radiates and fades instead.
create_star = ya.create_sprite(:viewport, 'mp_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('mp_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.14, 'mp_star', :target, 0, 1.35, distortion: :SQUARE010_DISTORTION),
    # ya.rotation is in DEGREES (Water Shuriken uses 1080 for three full turns).
    ya.rotation(0.14, 'mp_star', 0, -12)
  ),
  ya.parallel(
    ya.particle_zoom(0.28, 'mp_star', :target, 1.35, 1.6),
    ya.opacity_change(0.28, 'mp_star', 255, 0)
  ),
  ya.dispose_sprite('mp_star')
)

animation_target = ya.player(
  ya.parallel(create_fist, create_star),
  ya.resolved(
    ya.parallel(
      fist_animation,
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.26, -15, 6)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.42, :target, 7, 15)),
      # Yellow-green sparks, passing behind the battlers like the other impact bursts.
      ya.impact_burst(:target, delay: impact_at, count: 18, duration: 0.42, radius: 60,
                      tone: [0.88, 1, 0.3])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/mega_punch'),
    ya.parallel(
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # step is the duration of ONE oscillation in seconds, not the whole shake. Amplitude 4
      # matches an 80-power hit on the Magnitude scale.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(5, 0.07, 4))
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:mega_punch, :first_use, animation_user, animation_target)
