ya = Yuki::Animation
# Focus Blast — a long three-stage charge (2.6s) before the sphere bursts on the target. No
# lunge: this is a ranged attack. Two-phase sprite-sheet animation: frames play anchored on the
# user, then the sprite jumps instantly to the target anchor (rescaled) for the release.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.085], [1, 0.085], [2, 0.085], [1, 0.085], [2, 0.085], [1, 0.085], [2, 0.085], [1, 0.085],
                 [2, 0.085], [3, 0.085], [4, 0.085], [3, 0.085], [4, 0.085], [3, 0.085], [4, 0.085], [3, 0.085],
                 [4, 0.085], [5, 0.085], [6, 0.085], [5, 0.085], [6, 0.085], [5, 0.085], [6, 0.085], [5, 0.085],
                 [6, 0.085], [7, 0.5]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[7, 0.5], [8, 0.1], [9, 0.1], [10, 0.1], [11, 0.1], [12, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/focus_blast', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/focus_blast'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:focus_blast, :first_use, animation_user, animation_target)
