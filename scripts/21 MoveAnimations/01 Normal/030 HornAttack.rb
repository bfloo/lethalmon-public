ya = Yuki::Animation
# Horn Attack — a horn thrusts into the target, followed by a shockwave ring and a burst of white
# particles.
#
# The horn is BANK-RELATIVE (one sprite per side, tip pointing in the direction of the thrust) but
# ANCHORED ON THE TARGET, since that's what gets struck. The sprite's origin sits on the horn's
# TIP (measured per sprite), so the tip is what lands on the impact point and the zoom scales
# around it.
#
# horn_attack.ogg (0.493s) peaks IMMEDIATELY (a plateau from 0.00 to 0.15s), like Mach Punch: the
# hit has no wind-up. The horn strikes at 0.12s, inside that plateau, and everything resolves by
# ~0.6s. The user's lunge starts at 0 and peaks at 0.175s, the midpoint of its own duration.
horn_z = 600         # horn passes in front of the battlers
ring_z = 595         # shockwave just behind the horn
burst_z = 590        # white burst under both, still in front of the battlers
impact_y = -32       # horn strikes the target's BODY, not its feet
jab_x = 18           # horn's starting pull-back, along the thrust axis (2:1 ratio of user_lunge)
jab_y = 9
horn_zoom = 1.35     # 36x33 source scales to ~49px on screen, close to Mach Punch's fist
thrust_time = 0.12   # impact at 0.12s, inside the sound's peak plateau
hold_time = 0.23     # horn stays planted until 0.35s
fade_time = 0.15     # fades out by 0.50s, matching the sound's end (0.493s)
impact_at = thrust_time
ring_time = 0.35     # ring opens and fades between 0.12s and 0.47s
ring_zoom_in = 0.25
ring_zoom_out = 1.35 # 64x48 source scales up to ~86x65px at its widest, enough to encircle the target

# --- Horn: appears pulled back, thrusts in, stays planted, then fades ---
build_horn = lambda do |sheet, tip_x, tip_y, start_x, start_y|
  next ya.player(
    ya.create_sprite(:viewport, :horn, Sprite, nil, [:load, sheet, :animation],
                     [:zoom=, 0], [:z=, horn_z], [:set_origin, tip_x, tip_y]),
    ya.resolved(
      ya.particle_zoom(0, :horn, :target, horn_zoom, horn_zoom),
      ya.particle_on_sprite_command(:horn, :target, start_x, start_y),
      ya.move_particle_on_sprite(thrust_time, :horn, :target, start_x, start_y, 0, impact_y),
      ya.wait(hold_time),
      ya.opacity_change(fade_time, :horn, 255, 0)
    ),
    ya.dispose_sprite(:horn)
  )
end

horn_animation = ya.user_bank_relative_animation([
  build_horn.call('moves/horn_attack_0', 35, 1, -jab_x, impact_y + jab_y), # bank 0: tip points up-right
  build_horn.call('moves/horn_attack_1', 0, 32, jab_x, impact_y - jab_y)   # bank 1: tip points down-left
])

# --- Shockwave: jagged ring opens from the impact point ---
# The ellipse shape is baked into the 64x48 resource, so a single zoom is enough, no zoom_x/zoom_y.
ring_animation = ya.player(
  ya.create_sprite(:viewport, :ring, Sprite, nil, [:load, 'moves/horn_attack_ring', :animation],
                   [:opacity=, 0], [:zoom=, 0], [:z=, ring_z], [:set_origin, 32, 24]),
  ya.resolved(
    ya.particle_on_sprite_command(:ring, :target, 0, impact_y),
    ya.wait(impact_at),
    ya.send_command_to(:ring, :opacity=, 255),
    ya.parallel(
      ya.wait(ring_time), # neutral first argument (ya.parallel requires one)
      ya.scalar(ring_time, :ring, :zoom=, ring_zoom_in, ring_zoom_out),
      ya.opacity_change(ring_time, :ring, 255, 0)
    )
  ),
  ya.dispose_sprite(:ring)
)

# --- Target side: horn + shockwave + white burst + hit shake ---
# impact_burst in near-white, with z: set so it passes in front of the battlers instead of behind
# them.
animation_target = ya.parallel(
  ya.wait(0.6), # neutral first argument (ya.parallel requires one)
  horn_animation,
  ring_animation,
  ya.impact_burst(:target, delay: impact_at, count: 14, duration: 0.45, radius: 55,
                  tone: [1, 1, 0.95], z: burst_z),
  ya.player(ya.wait(impact_at), ya.sprite_shake(0.2, :target, 5, 3))
)

# Contact hit: the lunge starts immediately, matching the sound.
animation_user = ya.player(
  ya.se_play('moves/horn_attack'),
  ya.user_lunge(0.35, 22, -11)
)

Battle::MoveAnimation.register_specific_animation(:horn_attack, :first_use, animation_user, animation_target)
