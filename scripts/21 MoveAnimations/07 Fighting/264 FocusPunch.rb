ya = Yuki::Animation
# Focus Punch — two-phase attack: the user charges (particle rings, a pink tone shift, a body
# shake) before throwing the punch. The pack ships the charge and the punch as two separate
# sound files; part2 is scheduled at a fixed 2.00s offset rather than chained after part1 ends.
focus_end = 2.00
impact_at = 2.10
lunge_start = 2.05
fist_zoom = 2.8
particle_z = 600
body_y = -30
focus_tone = [1, 0.62, 0.86]

# --- 1: the charge ---
# Three rings spaced apart so the energy rises in waves. prefix is required whenever an
# animation opens more than one ring: without it, the second ring would drive the first one's
# sprites.
focus_rings = [0.25, 0.85, 1.45].map.with_index do |delay, i|
  next ya.impact_ring(:user, delay: delay, count: 12, duration: 0.55, radius: 62, offset_y: body_y,
                      zoom: 0.9, tone: focus_tone, z: particle_z, prefix: "fp_ring_#{i}")
end

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/focus_punch_part1'),
    ya.parallel(
      *focus_rings,
      ya.player(ya.wait(0.2), ya.sprite_shake(focus_end - 0.3, :user, 6, 10)),
      ya.player(ya.wait(0.2), ya.compress(0.8, :user, -0.07, 0.09, iteration: 2)),
      # stop_gif_animation= freezes the sprite's own animation while the tone shift is active;
      # it must be explicitly released afterwards or the sprite stays frozen.
      ya.player(
        ya.wait(0.3),
        ya.send_command_to(:user, :stop_gif_animation=, true),
        ya.send_command_to(:user, :set_tone_to, 0.7, 0.35, 0.6, 0.4),
        ya.wait(1.35),
        ya.send_command_to(:user, :reset_tone_status),
        ya.send_command_to(:user, :stop_gif_animation=, false)
      ),
      # --- 2: the punch ---
      ya.player(ya.wait(focus_end), ya.se_play('moves/focus_punch_part2')),
      ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11)),
      # step is the duration of a single oscillation, not the whole shake.
      ya.player(ya.wait(impact_at), ya.battle_screen_shake(8, 0.075, 5))
    )
  )
)

# --- Target side: the fist and the impact ---
create_fist = ya.create_sprite(:viewport, 'fp_fist', Sprite, nil,
                               [:load, 'moves/mega_punch_fist', :animation],
                               [:zoom=, 0], [:z=, particle_z + 10], [:set_origin, 12, 9])
create_star = ya.create_sprite(:viewport, 'fp_star', Sprite, nil,
                               [:load, 'moves/comic_burst', :animation],
                               [:zoom=, 0], [:z=, particle_z + 5], [:set_origin, 32, 32])

fist_animation = ya.player(
  ya.wait(focus_end - 0.02),
  ya.particle_on_sprite_command('fp_fist', :user, 0, body_y),
  ya.particle_zoom(0.05, 'fp_fist', :user, 0, fist_zoom),
  ya.parallel(
    ya.particle_move_to_sprite_offset(0.15, 'fp_fist', :user, :target, 0, body_y),
    ya.particle_zoom(0.15, 'fp_fist', :user, fist_zoom, fist_zoom * 1.2,
                     distortion: :SQUARE010_DISTORTION)
  ),
  ya.parallel(
    ya.particle_zoom(0.2, 'fp_fist', :target, fist_zoom * 1.2, fist_zoom * 0.85),
    ya.opacity_change(0.2, 'fp_fist', 255, 0)
  ),
  ya.dispose_sprite('fp_fist')
)

star_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command('fp_star', :target, 0, body_y),
  ya.parallel(
    ya.particle_zoom(0.14, 'fp_star', :target, 0, 1.55, distortion: :SQUARE010_DISTORTION),
    ya.rotation(0.14, 'fp_star', 0, 15)
  ),
  ya.parallel(
    ya.particle_zoom(0.3, 'fp_star', :target, 1.55, 1.85),
    ya.opacity_change(0.3, 'fp_star', 255, 0)
  ),
  ya.dispose_sprite('fp_star')
)

animation_target = ya.player(
  ya.parallel(create_fist, create_star),
  ya.resolved(
    ya.parallel(
      fist_animation,
      star_animation,
      ya.player(ya.wait(impact_at), ya.target_lunge(0.3, -18, 8)),
      ya.player(ya.wait(impact_at), ya.sprite_shake(0.5, :target, 7, 15)),
      ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.45, radius: 68,
                      tone: [1, 0.72, 0.9])
    )
  )
)

Battle::MoveAnimation.register_specific_animation(:focus_punch, :first_use, animation_user, animation_target)
