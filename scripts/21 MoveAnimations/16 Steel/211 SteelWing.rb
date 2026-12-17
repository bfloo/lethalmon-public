ya = Yuki::Animation
# Steel Wing — the user unfolds its wing then slams it into the target.
# Two-phase animation (:user -> :target): frames play anchored on one sprite, then the sprite
# teleports instantly to the next anchor (rescaled) for the second phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.125], [1, 0.125], [2, 0.125], [3, 0.125], [4, 0.125], [5, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }
frame_waits_2 = [[5, 0.1], [6, 0.075], [7, 0.075], [8, 0.075], [9, 0.075], [10, 0.075], [11, 0.075], [12, 0.075],
                 [13, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/steel_wing', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.65, 0.65),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/steel_wing'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.65, 0.65),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  # Timed on the frame, not the audio: the SE hits at 0.65-0.80s but the wing only reaches the
  # target at 0.925s.
  ya.player(ya.wait(0.8), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:steel_wing, :first_use, animation_user, animation_target)
