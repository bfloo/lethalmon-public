ya = Yuki::Animation
# Revenge — the user takes a hit, then strikes back. Two-phase sprite-sheet animation: frames
# play anchored on the user, then the sprite jumps instantly to the target anchor (rescaled)
# for the second half.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[5, 0.1], [6, 0.1], [7, 0.1], [8, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/revenge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/revenge'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts when the impact jumps over to the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.95), ya.user_lunge(0.35, 22, -11))
)

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.95, tone: [1, 0.65, 0.2]))

Battle::MoveAnimation.register_specific_animation(:revenge, :first_use, animation_user, animation_target)
