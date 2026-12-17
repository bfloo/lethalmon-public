ya = Yuki::Animation
# Waterfall — the user surges through a torrent of water and slams into the target, lunging on impact.
# Two-phase animation (:user -> :target): the frames play anchored on the user, then the sprite
# is instantly repositioned onto the target (rescaled for the new anchor) for the remaining frames.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.095], [1, 0.095], [2, 0.095], [3, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[3, 0.25], [4, 0.095], [5, 0.095], [6, 0.095], [7, 0.095], [8, 0.095], [9, 0.095], [10, 0.095],
                 [11, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/waterfall', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/waterfall'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts when the sprite teleports onto the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.485), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:waterfall, :first_use, animation_user, animation_target)
