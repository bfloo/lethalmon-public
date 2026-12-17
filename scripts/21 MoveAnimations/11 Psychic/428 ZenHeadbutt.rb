ya = Yuki::Animation
# Zen Headbutt — a psychic charge builds on the user's head, then the same sprite jumps onto the
# target for the impact, with the user lunging forward at that instant.
#
# Both phases share one sprite: it teleports from :user to :target mid-animation and re-anchors
# on the new origin rather than being recreated.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.18], [4, 0.18], [5, 0.18], [6, 0.18]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[7, 0.12], [8, 0.12]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/zen_headbutt', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/zen_headbutt'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

# The user's lunge fires at the moment the impact teleports onto the target.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.36), ya.user_lunge(0.35, 22, -11))
)

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 1.3, tone: [1, 0.5, 0.85]))

Battle::MoveAnimation.register_specific_animation(:zen_headbutt, :first_use, animation_user, animation_target)
