ya = Yuki::Animation
# Pin Missile — three needles fly from the user to the target, each triggering its own hit, timed
# to the sound file's three loudness plateaus (0.45s / 0.70s / 0.95s).
#
# Reuses Horn Attack's resources as-is (moves/horn_attack_0/_1.png needles,
# moves/horn_attack_ring.png shockwave). Not a contact move, so the user does not lunge.
horn_z = 601           # explicit z, or the sprite would render behind the battlers
ring_z = 596
burst_z = 592
horn_zoom = 1.1
horn_travel = 0.3      # flight duration of one needle
impact_y = -30         # needles strike the target's body
impacts = [0.45, 0.7, 0.95]
ring_time = 0.28
ring_zoom_in = 0.2
ring_zoom_out = 0.85

# --- The three needles fly from the user to the target ---
# Bank-relative: the needle sprite differs by side, with its origin pinned on the tip (measured in
# pixels) so the tip is what lands on the target. particle_move_to_sprite with zero offsets goes
# from the user's center to the target's center, matching a melee-style projectile path.
build_horns = lambda do |sheet, tip_x, tip_y|
  horns = impacts.each_index.map { |i| :"pin_horn_#{i}" }

  creations = horns.map do |name|
    ya.create_sprite(:viewport, name, Sprite, nil, [:load, sheet, :animation],
                     [:zoom=, 0], [:z=, horn_z], [:set_origin, tip_x, tip_y])
  end

  flights = horns.map.with_index do |name, i|
    ya.player(
      ya.wait(impacts[i] - horn_travel),
      ya.particle_zoom(0, name, :user, horn_zoom, horn_zoom),
      ya.particle_move_to_sprite(horn_travel, name, :user, :target, 0, 0),
      # The needle vanishes on impact; the shockwave ring takes over from there.
      ya.send_command_to(name, :zoom=, 0)
    )
  end

  next ya.player(
    ya.parallel(*creations),
    ya.resolved(ya.parallel(*flights)),
    ya.parallel(*horns.map { |name| ya.dispose_sprite(name) })
  )
end

horn_animation = ya.user_bank_relative_animation([
  build_horns.call('moves/horn_attack_0', 35, 1),  # Bank 0: tip points up-right
  build_horns.call('moves/horn_attack_1', 0, 32)   # Bank 1: tip points down-left
])

# --- The three shockwave rings, one per impact ---
ring_animations = impacts.each_with_index.map do |at, i|
  name = :"pin_ring_#{i}"
  ya.player(
    ya.create_sprite(:viewport, name, Sprite, nil, [:load, 'moves/horn_attack_ring', :animation],
                     [:opacity=, 0], [:zoom=, 0], [:z=, ring_z], [:set_origin, 32, 24]),
    ya.resolved(
      ya.particle_on_sprite_command(name, :target, 0, impact_y),
      ya.wait(at),
      ya.send_command_to(name, :opacity=, 255),
      ya.parallel(
        ya.wait(ring_time), # neutral first argument: ya.parallel plays its first argument last
        ya.scalar(ring_time, name, :zoom=, ring_zoom_in, ring_zoom_out),
        ya.opacity_change(ring_time, name, 255, 0)
      )
    ),
    ya.dispose_sprite(name)
  )
end

# --- The three white bursts ---
# prefix: is required here: the helper names its sprites burst_0..n internally, so three calls
# without a prefix would collide over the same sprite names. The delay goes through delay: rather
# than a preceding wait, since the helper wraps its own ya.resolved which would double the delay.
burst_animations = impacts.each_with_index.map do |at, i|
  ya.impact_burst(:target, delay: at, count: 9, duration: 0.32, radius: 42,
                  tone: [1, 1, 0.95], z: burst_z, prefix: "pin_burst_#{i}")
end

animation_target = ya.parallel(
  ya.wait(1.4), # neutral first argument: ya.parallel plays its first argument last
  *ring_animations,
  *burst_animations
)

animation_user = ya.player(
  ya.se_play('moves/pin_missile'),
  horn_animation
)

Battle::MoveAnimation.register_specific_animation(:pin_missile, :first_use, animation_user, animation_target)
