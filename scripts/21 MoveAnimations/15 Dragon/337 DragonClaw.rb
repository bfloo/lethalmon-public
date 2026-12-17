ya = Yuki::Animation
# Dragon Claw — the user winds up, holds on the hinge frame, then slashes the target at the
# audio peak, lunging on impact.
# Two-phase animation (:user -> :target): frames play anchored on one sprite, then the sprite
# teleports instantly to the next anchor (rescaled) for the second phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.055],
                 [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.055], [12, 0.39]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[13, 0.075], [14, 0.075], [15, 0.075], [16, 0.075], [17, 0.075], [18, 0.075], [19, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dragon_claw', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/dragon_claw'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# Timed on the audio peak (1.15-1.30s), not on the teleport.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.05), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:dragon_claw, :first_use, animation_user, animation_target)
