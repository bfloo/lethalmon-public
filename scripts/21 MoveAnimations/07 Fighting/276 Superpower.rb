ya = Yuki::Animation
# Superpower — the pack's own charge sheet (power streaks rising, frames 0 to 10) slowed down to
# match superpower.ogg, whose tension holds until 1.10s before a sharp peak at 1.15-1.20s. The
# impact swaps in the Drain Punch fist plus a red particle burst instead of the pack's drawn fist.
fist_z = 600
burst_z = 590
fist_y = -38            # strikes the target's body, not its feet
impact_at = 1.035       # end of the charge: the fist lands just before the sound's peak
fist_zoom_in = 6.5
fist_crush = 1.45
fist_zoom = 1.7
crush_time = 0.13
settle_time = 0.07
hold_time = 0.25
fade_time = 0.2
burst_at = 1.15         # burst fires with the sound's peak, while the fist is still crushing
burst_tone = [1, 0.15, 0.1]
shake_amplitude = 3
shake_count = 12

# --- 1: the user's charge (pack sheet, frames 0 to 10) ---
frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.085], [6, 0.085],
               [7, 0.085], [8, 0.085], [9, 0.085], [10, 0.085]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

charge_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/superpower', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/superpower'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  charge_animation,
  # A user_lunge peaks at the midpoint of its duration, so starting it at 1.05s puts its peak
  # (1.225s) inside the sound's held plateau.
  ya.player(ya.wait(1.05), ya.user_lunge(0.35, 22, -11))
)

# --- 2: the fist lands on the target ---
create_fist = ya.create_sprite(:viewport, :fist, Sprite, nil, [:load, 'moves/drain_punch_fist', :animation],
                               [:zoom=, 0], [:z=, fist_z], [:set_origin, 12, 9])

fist_animation = ya.player(
  ya.wait(impact_at),
  ya.particle_on_sprite_command(:fist, :target, 0, fist_y),
  # Two-stage crush rather than a single eased zoom: no built-in distortion gives an overshoot
  # (SMOOTH is an ease-in-out), and distortions are Procs, so a custom one can't be written here.
  # The fall overshoots rest size, the recoil settles it back.
  ya.particle_zoom(crush_time, :fist, :target, fist_zoom_in, fist_crush),
  ya.particle_zoom(settle_time, :fist, :target, fist_crush, fist_zoom),
  ya.parallel(
    ya.player(ya.wait(hold_time), ya.opacity_change(fade_time, :fist, 255, 0)),
    ya.sprite_shake(hold_time + fade_time, :fist, shake_amplitude, shake_count)
  )
)

animation_target = ya.player(
  create_fist,
  ya.resolved(fist_animation),
  ya.dispose_sprite(:fist)
)

# --- 3: red burst, behind the fist ---
# Declared as a top-level parallel rather than wrapped in ya.player(ya.wait(x), ...): impact_burst
# already contains its own ya.resolved, whose internal delay would double if triggered late. The
# delay goes through the delay: argument instead.
animation_target = ya.parallel(
  animation_target,
  ya.impact_burst(:target, delay: burst_at, count: 20, duration: 0.5, radius: 60, tone: burst_tone, z: burst_z)
)

Battle::MoveAnimation.register_specific_animation(:superpower, :first_use, animation_user, animation_target)
