ya = Yuki::Animation
# Frustration — the user builds up resentment, then the sprite teleports onto the target to
# unleash it, with a lunge on contact.
#
# Two-phase animation (:user then :target): frames play anchored on one sprite, then the sprite
# teleports instantly onto the other anchor (rescaled to match).
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.085], [1, 0.085], [2, 0.15], [3, 0.085], [4, 0.085], [5, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[5, 0.3], [6, 0.085], [7, 0.085], [8, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/frustration', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/frustration'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  # Timed one frame after the impact begins, at the sound's peak.
  ya.player(ya.wait(1.025), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:frustration, :first_use, animation_user, animation_target)
