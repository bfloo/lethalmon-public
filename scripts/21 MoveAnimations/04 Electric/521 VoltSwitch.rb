ya = Yuki::Animation
# Volt Switch — the user charges an electric orb and hurls it at the target; the Pokemon switch
# itself is handled by the engine.
#
# Two-phase animation (:user -> :target): frames play anchored on the user, then the sprite
# teleports onto the target for the second phase, rescaled onto the new anchor.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.18], [4, 0.4]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[4, 0.4], [5, 0.085], [6, 0.12], [7, 0.12], [5, 0.085], [6, 0.12], [7, 0.12]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/volt_switch', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/volt_switch'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:volt_switch, :first_use, animation_user, animation_target)
