ya = Yuki::Animation
# Facade — the user works itself into a rage (1.9s) before striking the target.
#
# Two-phase animation (:user -> :target): frames play on one anchor, then the sprite jumps
# instantly to the next anchor with a rescale.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.085], [1, 0.085], [2, 0.15], [3, 0.085], [4, 0.085], [5, 0.15], [6, 0.085], [7, 0.085],
                 [8, 0.15], [9, 0.085], [10, 0.085], [11, 0.15], [12, 0.085], [13, 0.085], [14, 0.15], [15, 0.085],
                 [16, 0.085], [17, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[17, 0.1], [18, 0.085], [19, 0.085], [20, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/facade', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/facade'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The lunge is timed to the audio peak (facade.ogg peaks around 1.65-1.80s), not to the sprite's
# teleport to the target anchor at 1.97s. It starts at 1.5s so its own peak — at the midpoint of
# its duration — lands at 1.675s, on the sound.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.5), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:facade, :first_use, animation_user, animation_target)
