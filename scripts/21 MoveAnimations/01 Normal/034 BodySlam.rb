ya = Yuki::Animation
# Body Slam — full-body slam: the target sprite is squashed on impact. ya.compress widens it on X
# and flattens it on Y; the default SQUARE010 distortion eases it back to its normal shape
# (3 frames of 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
squash = ya.player(ya.wait(0.1), ya.compress(0.25, :target, 0.15, -0.4))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/body_slam', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/body_slam'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), squash)
  ),
  ya.dispose_sprite(:sprite)
)

# Tight impact burst, timed to the near-immediate hit.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.1, count: 14, radius: 45, tone: [1, 0.95, 0.75]))

Battle::MoveAnimation.register_specific_animation(:body_slam, :first_use, animation_user, animation_target)
