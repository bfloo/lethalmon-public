ya = Yuki::Animation
# Shadow Ball — a ghostly orb charged by the user then bursting on the target.
# Two-phase animation: frames play anchored on :user, then the sprite teleports instantly to
# :target (rescaled) for the ending.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085],
                 [8, 0.085], [9, 0.085], [10, 0.085], [11, 0.085], [12, 0.085], [13, 0.085], [14, 0.085], [15, 0.085],
                 [16, 0.085], [17, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[18, 0.085], [19, 0.085], [20, 0.085], [21, 0.085], [22, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/shadow_ball', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/shadow_ball'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:shadow_ball, :first_use, animation_user, animation_target)
