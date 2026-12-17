ya = Yuki::Animation
# Lick — a big lick on the target, with the user lunging forward and the target dragged along
# by the tongue.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.18], [3, 0.15], [4, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# The target sticks to the tongue and follows its motion: its sprite narrows and stretches
# upward (a < 0, b > 0) while rising 7px. The rise uses sprite_lunge rather than target_lunge
# because it has a fixed screen direction (upward) that must never flip with the user's bank.
# Timed on frames 2-3, the actual lick.
parallel_to_frames = ya.player(ya.wait(0.25), ya.parallel(ya.compress(0.45, :target, -0.1, 0.16), ya.sprite_lunge(0.45, :target, 0, -7)))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/lick', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/lick'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:lick, :first_use, animation_user, animation_target)
