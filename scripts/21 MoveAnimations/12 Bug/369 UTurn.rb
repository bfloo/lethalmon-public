ya = Yuki::Animation
# U-turn — the user flashes through the target and back.
# Three-phase animation (:user -> :target -> :user): frames play anchored on one sprite, then
# the sprite teleports instantly to the next anchor (rescaled) for the following phase.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.25]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[1, 0.25], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.05]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_3 = [[5, 0.05], [6, 0.1], [7, 0.1], [0, 0.1]]
sprite_frames_3 = frame_waits_3.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/u_turn', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/u_turn'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    *sprite_frames_2,
    ya.particle_on_sprite_command(:sprite, :user),
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    *sprite_frames_3
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:u_turn, :first_use, animation_user, animation_target)
