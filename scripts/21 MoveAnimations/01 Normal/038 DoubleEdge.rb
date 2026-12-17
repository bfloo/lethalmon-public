ya = Yuki::Animation
# Double Edge — reckless charge: the user circles twice before lunging in, and the target is
# knocked back on impact (3 frames of 104x192).
animation_user = ya.player(
  # Two loops around the user's position; radius differs per bank due to perspective.
  ya.user_bank_relative_animation([
    ya.ellipse(0.6, :user, 18, 9, turn: 2),  # Bank 0 (player side)
    ya.ellipse(0.6, :user, 11, -5, turn: 2)  # Bank 1 (enemy side)
  ]),
  ya.user_lunge(0.35, 22, -11)
)

frame_waits = [[0, 0.7], [1, 0.12], [2, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# Target knockback, timed to the impact (frame 1, 0.7s into the frame sequence).
parallel_to_frames = ya.player(ya.wait(0.55), ya.target_lunge(0.3, 14, -7))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/double_edge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/double_edge'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

# Wider impact burst: this and Self-Destruct are the hardest hits in the set.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.7, count: 22, radius: 65, tone: [1, 0.95, 0.75]))

Battle::MoveAnimation.register_specific_animation(:double_edge, :first_use, animation_user, animation_target)
