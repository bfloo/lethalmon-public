ya = Yuki::Animation
# Power Whip — built on the official Vine Whip animation's sprite sheet, zoomed x2 for a thicker
# vine, with an added green shockwave ring and light screen shake on impact.
#
# The sheet (graphics/animations/vine-whip) is an 8x9 grid of 200x200 cells read row by row, not a
# single strip, hence the nested flat_map (other animations here only index along x). Only 7 of
# its 8 columns and 8 of its 9 rows are played, matching the official animation.
cell = 200
columns = 7
rows = 8
frame_time = 0.015     # fast cadence: the crack must read as sharp and sudden
whip_zoom = 2
impact_at = 0.24        # one frame after the ring appears on the sheet
ring_z = 595             # the shockwave, in front of the battlers
burst_z = 590            # the burst, behind the ring but still in front of the battlers
impact_y = -30           # the impact reads on the target's body, not its feet
ring_time = 0.4
ring_zoom_in = 0.35
ring_zoom_out = 1.5

# --- The vine, official sheet read as a grid ---
whip_frames = rows.times.flat_map do |i|
  next columns.times.flat_map do |j|
    [ya.send_command_to(:sprite, :set_rect, cell * j, cell * i, cell, cell), ya.wait(frame_time)]
  end
end

whip_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'vine-whip', :animation],
                   [:set_rect, 0, 0, cell, cell], [:zoom=, 0], [:set_origin, cell / 2, cell / 2]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, whip_zoom, whip_zoom),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/power_whip'),
    *whip_frames
  ),
  ya.dispose_sprite(:sprite)
)

# --- Green shockwave ring, built the same way as Horn Attack's ---
ring_animation = ya.player(
  ya.create_sprite(:viewport, :ring, Sprite, nil, [:load, 'moves/power_whip_ring', :animation],
                   [:opacity=, 0], [:zoom=, 0], [:z=, ring_z], [:set_origin, 36, 27]),
  ya.resolved(
    ya.particle_on_sprite_command(:ring, :target, 0, impact_y),
    ya.wait(impact_at),
    ya.send_command_to(:ring, :opacity=, 255),
    ya.parallel(
      ya.wait(ring_time), # neutral first argument (ya.parallel plays its first entry last)
      ya.scalar(ring_time, :ring, :zoom=, ring_zoom_in, ring_zoom_out),
      ya.opacity_change(ring_time, :ring, 255, 0)
    )
  ),
  ya.dispose_sprite(:ring)
)

# --- Target side: vine + ring + green impact burst ---
animation_target = ya.parallel(
  ya.wait(0.9), # neutral first argument (ya.parallel plays its first entry last)
  whip_animation,
  ring_animation,
  ya.impact_burst(:target, delay: impact_at, count: 20, duration: 0.45, radius: 60,
                  tone: [0.6, 1, 0.5], z: burst_z)
)

# --- User side: lunge + light screen shake ---
# Screen shake is a global effect, so it lives on the user's side only — never on the target's,
# which the engine would duplicate in double battles.
animation_user = ya.parallel(
  ya.wait(0.1),
  ya.user_lunge(0.35, 22, -11),
  ya.player(ya.wait(impact_at), ya.battle_screen_shake(3, 0.06, 2))
)

Battle::MoveAnimation.register_specific_animation(:power_whip, :first_use, animation_user, animation_target)
