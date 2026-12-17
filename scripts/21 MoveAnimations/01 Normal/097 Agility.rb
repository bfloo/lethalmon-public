ya = Yuki::Animation
# Agility — speed lines sweep across the screen while the user shifts side to side
# (8 frames of 540x191).
#
# Screen-space effect: the sheet is centered on the screen (set_position 160, 120) rather than
# anchored to a battler, so its zoom is absolute and opacity is lowered to keep the battle
# readable underneath it.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [7, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/agility', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 180]),
  ya.resolved(
    ya.se_play('moves/agility'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  ya.player(
    ya.user_lunge(0.24, 26, 0),
    ya.user_lunge(0.24, -26, 0),
    ya.user_lunge(0.24, 26, 0),
    ya.user_lunge(0.24, -26, 0)
  )
)

Battle::MoveAnimation.register_specific_animation(:agility, :first_use, animation_user, animation_target)
