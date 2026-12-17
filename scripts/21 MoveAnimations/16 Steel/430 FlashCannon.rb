ya = Yuki::Animation
# Flash Cannon — a light cannon charged by the user then fired at the target.
# Two-phase animation (:user -> :target): frames play anchored on one sprite, then the sprite
# teleports instantly to the next anchor (rescaled) for the second phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [2, 0.12], [3, 0.12], [2, 0.12], [3, 0.12],
                 [4, 0.12], [5, 0.12], [4, 0.12], [5, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [7, 0.12],
                 [6, 0.12], [7, 0.12], [6, 0.12], [7, 0.12], [8, 0.3]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[8, 0.3], [7, 0.085], [9, 0.085], [10, 0.085], [11, 0.085], [9, 0.085], [10, 0.085], [11, 0.085],
                 [9, 0.085], [10, 0.085], [11, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/flash_cannon', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/flash_cannon'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:flash_cannon, :first_use, animation_user, animation_target)
