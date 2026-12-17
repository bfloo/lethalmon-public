ya = Yuki::Animation
# Lava Plume — an eruption of lava around the user, with a light screen shake (4 frames of
# 104x192). Hits every other battler, but the sound effect is anchored on the user, so it plays
# only once even when it hits several targets.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [4, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/lava_plume', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 2, 2),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/lava_plume'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The screen shake belongs on the user side: the target-side animation is duplicated once per
# target in double battles.
animation_user = ya.parallel(
  main_animation,
  ya.battle_screen_shake(4, 0.09, 3)
)

Battle::MoveAnimation.register_specific_animation(:lava_plume, :first_use, animation_user, animation_target)
