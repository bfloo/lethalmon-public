ya = Yuki::Animation
# Final Gambit — the user gathers its strength, then sacrifices itself against the target.
# Two-phase sprite-sheet animation: frames play anchored on the user, then the sprite jumps
# instantly to the target anchor (rescaled) for the second half.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.18], [4, 0.25]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[4, 0.25], [5, 0.085], [6, 0.085], [7, 0.085], [5, 0.085], [6, 0.085], [7, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/final_gambit', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/final_gambit'),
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
  ya.player(ya.wait(1.3), ya.battle_screen_shake(8, 0.075, 5))
)

Battle::MoveAnimation.register_specific_animation(:final_gambit, :first_use, animation_user, animation_target)
