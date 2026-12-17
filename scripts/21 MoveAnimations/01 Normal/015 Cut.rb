ya = Yuki::Animation
# Cut — two thin pink-magenta blades cross over the target.
#
# No burst, no explosion: Cut is a slashing hit, carried by the thinness of the stroke. The blade
# sprite (moves/cut_blade.png) is a crescent shape, directional rather than radiating like an orb
# or exploding like a star, so the animation can orient it along the direction of the cut.
#
# cut.ogg (1.07s) winds up at 0.15s and peaks at 0.40s, so the two blades land at 0.32s and 0.44s,
# bracketing the peak, and user_lunge starts at 0.30s to peak at 0.475s, 0.075s after the sound's
# peak.
first_slash = 0.32
second_slash = 0.44
lunge_start = 0.30
slash_life = 0.26
particle_z = 600
body_y = -30

# The two blades cross diagonally in OPPOSITE directions, which is Cut's visual signature. Each
# entry: blade angle, start offset, end offset. angle= is in DEGREES, turning counter-clockwise
# with the screen's y axis pointing down.
slashes = [
  { name: 'cut_a', delay: first_slash,  angle: -55, from: [-46, -66], to: [42, 10] },
  { name: 'cut_b', delay: second_slash, angle: 55,  from: [-46, 14],  to: [42, -62] }
]

create_slashes = slashes.map do |s|
  next ya.create_sprite(:viewport, s[:name], Sprite, nil, [:load, 'moves/cut_blade', :animation],
                        [:opacity=, 0], [:z=, particle_z], [:set_origin, 28, 28],
                        [:angle=, s[:angle]])
end

slash_animations = slashes.map do |s|
  from_x, from_y = s[:from]
  to_x, to_y = s[:to]
  next ya.player(
    ya.wait(s[:delay]),
    ya.send_command_to(s[:name], :opacity=, 255),
    ya.parallel(
      # move_particle_on_sprite moves between two COMPUTED offsets around the target, giving a
      # straight, oriented path, unlike radius_move which picks a random angle.
      ya.move_particle_on_sprite(slash_life, s[:name], :target, from_x, body_y + from_y,
                                 to_x, body_y + to_y),
      ya.scalar(slash_life, s[:name], :zoom=, 1.5, 2.2),
      ya.player(ya.wait(slash_life * 0.45), ya.opacity_change(slash_life * 0.55, s[:name], 255, 0))
    ),
    ya.dispose_sprite(s[:name])
  )
end

animation_target = ya.player(
  ya.parallel(*create_slashes),
  ya.resolved(
    ya.parallel(
      *slash_animations,
      # The target reacts on the SECOND blade, which completes the cross.
      ya.player(ya.wait(second_slash + 0.04), ya.target_lunge(0.24, -12, 4)),
      ya.player(ya.wait(second_slash + 0.04), ya.sprite_shake(0.34, :target, 6, 15)),
      # Deliberately subtle and pink: a cut throws off little debris.
      ya.impact_burst(:target, delay: second_slash + 0.04, count: 10, duration: 0.35, radius: 44,
                      tone: [1, 0.5, 0.82])
    )
  )
)

animation_user = ya.player(
  ya.resolved(
    ya.se_play('moves/cut'),
    # No screen shake: 50 power, and a slashing hit doesn't shake the ground.
    ya.player(ya.wait(lunge_start), ya.user_lunge(0.35, 22, -11))
  )
)

Battle::MoveAnimation.register_specific_animation(:cut, :first_use, animation_user, animation_target)
