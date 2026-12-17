ya = Yuki::Animation
# Mach Punch — bare-fist priority strike with a small cyan-to-teal particle ring.
#
# mach_punch.ogg peaks immediately (0.00-0.15s): this is a priority move, so the fist lands at
# 0.05s with no windup, the opposite pacing of a charged punch like Superpower.
#
# impact_ring is used instead of impact_burst so the particles land evenly spaced around the
# fist rather than scattered at random angles. tone is left nil because the orb sprite already
# carries its own gradient: a tone whose alpha channel is 1 replaces the sprite's color outright
# (the shader does mix(frag, color, color.a)).
fist_z = 600
burst_z = 590
fist_y = -38            # strikes the target's body, not its feet
fist_delay = 0.05       # matches the sound's immediate peak
fist_zoom_in = 5.0
fist_zoom = 1.2
fist_crush = 1.0
crush_time = 0.11
settle_time = 0.06
hold_time = 0.3
fade_time = 0.2
burst_at = 0.16

# --- The fist strikes the target ---
create_fist = ya.create_sprite(:viewport, :fist, Sprite, nil, [:load, 'moves/mach_punch_', :animation],
                               [:zoom=, 0], [:z=, fist_z], [:set_origin, 23, 18])

fist_animation = ya.player(
  ya.wait(fist_delay),
  ya.particle_on_sprite_command(:fist, :target, 0, fist_y),
  # Two-stage crush: the fall overshoots rest size, the recoil settles it back — that overshoot
  # is what reads as impact weight.
  ya.particle_zoom(crush_time, :fist, :target, fist_zoom_in, fist_crush),
  ya.particle_zoom(settle_time, :fist, :target, fist_crush, fist_zoom),
  ya.wait(hold_time),
  ya.opacity_change(fade_time, :fist, 255, 0)
)

animation_target = ya.player(
  create_fist,
  ya.resolved(
    ya.se_play('moves/mach_punch'),
    fist_animation
  ),
  ya.dispose_sprite(:fist)
)

# --- Cyan particle ring, behind the fist ---
animation_target = ya.parallel(
  animation_target,
  ya.impact_ring(:target, delay: burst_at, count: 10, duration: 0.4, radius: 45,
                 offset_y: fist_y, zoom: 1.6, tone: nil,
                 sprite: 'moves/mach_punch_orb', origin: 16, z: burst_z)
)

# Contact move: the lunge starts immediately, in step with the fist.
animation_user = ya.user_lunge(0.35, 22, -11)

Battle::MoveAnimation.register_specific_animation(:mach_punch, :first_use, animation_user, animation_target)
