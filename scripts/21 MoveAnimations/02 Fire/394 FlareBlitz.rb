ya = Yuki::Animation
# Flare Blitz — the user ignites, then bursts on the target, lunging forward on impact.
#
# Two-phase animation (:user -> :target): frames play on one anchor, then the sprite jumps
# instantly to the next anchor, rescaled accordingly.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.1], [2, 0.1], [0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[3, 0.1], [4, 0.085], [5, 0.085], [6, 0.085]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/flare_blitz', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/flare_blitz'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge starts the moment the impact jumps to the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.8), ya.user_lunge(0.35, 22, -11))
)

Battle::MoveAnimation.register_specific_animation(:flare_blitz, :first_use, animation_user, animation_target)
