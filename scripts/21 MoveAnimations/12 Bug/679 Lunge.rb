ya = Yuki::Animation
# Lunge — the user winds up (0.45s suspended pose) then leaps onto the target.
# Two-phase animation (:user -> :target): frames play anchored on one sprite, then the sprite
# teleports instantly to the next anchor (rescaled) for the second phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.18], [4, 0.45]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[4, 0.45], [5, 0.12], [6, 0.12], [7, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/lunge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/lunge'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  # Timed on the audio peak (1.95-2.10s): the lunge peaks at 1.95s, during the impact frames.
  ya.player(ya.wait(1.775), ya.user_lunge(0.35, 22, -11))
)

# The leap is suspended for 0.45s after the teleport; the impact only becomes visible on
# frame 5 (1.72s), which is when the burst fires.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 1.8, tone: [0.8, 1, 0.35]))

Battle::MoveAnimation.register_specific_animation(:lunge, :first_use, animation_user, animation_target)
