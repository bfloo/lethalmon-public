ya = Yuki::Animation
# Fire Blast — two flames spin around the user, then the fire kanji bursts on the target with a
# screen shake.
#
# Two-phase animation (:user -> :target): frames play on one anchor, then the sprite jumps
# instantly to the next anchor, rescaled accordingly.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [0, 0.075], [1, 0.075], [2, 0.075],
                 [3, 0.075], [4, 0.075], [0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [0, 0.075],
                 [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.2]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[6, 0.1], [7, 0.1], [8, 0.1], [9, 0.1], [10, 0.1], [11, 0.1], [12, 0.1], [13, 0.1],
                 [14, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/fire_blast', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/fire_blast'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.9), ya.battle_screen_shake(6, 0.08, 3))
)

# Burn status tint: the kanji only reaches the target at 1.80s, at the end of the charge phase
# (animation runs 2.70s, sound 2.71s).
animation_target = ya.parallel(animation_target, ya.player(ya.wait(1.95), ya.status_tone(0.8, :target, :burn)))

Battle::MoveAnimation.register_specific_animation(:fire_blast, :first_use, animation_user, animation_target)
