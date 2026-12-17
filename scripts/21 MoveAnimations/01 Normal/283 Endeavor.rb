ya = Yuki::Animation
# Endeavor — a desperate effort: the effect bounces 4 times between user and target (8 phases).
# No lunge — the animation is already dense enough.
#
# Eight-phase animation (:user -> :target, repeated 4 times): frames play on one anchor, then the
# sprite jumps instantly to the next anchor with a rescale.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.085], [1, 0.085], [2, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[2, 0.1], [3, 0.085], [4, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_3 = [[0, 0.085], [1, 0.085], [2, 0.1]]
sprite_frames_3 = frame_waits_3.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_4 = [[2, 0.1], [3, 0.085], [4, 0.085]]
sprite_frames_4 = frame_waits_4.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_5 = [[0, 0.085], [1, 0.085], [2, 0.1]]
sprite_frames_5 = frame_waits_5.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_6 = [[2, 0.1], [3, 0.085], [4, 0.085]]
sprite_frames_6 = frame_waits_6.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_7 = [[0, 0.085], [1, 0.085], [2, 0.1]]
sprite_frames_7 = frame_waits_7.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_8 = [[2, 0.1], [3, 0.085], [4, 0.085]]
sprite_frames_8 = frame_waits_8.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/endeavor', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/endeavor'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2,
    ya.particle_on_sprite_command(:sprite, :user),
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    *sprite_frames_3,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_4,
    ya.particle_on_sprite_command(:sprite, :user),
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    *sprite_frames_5,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_6,
    ya.particle_on_sprite_command(:sprite, :user),
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    *sprite_frames_7,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_8
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:endeavor, :first_use, animation_user, animation_target)
