ya = Yuki::Animation
# Explosion — the user detonates in a flash (the most zoomed-in sheet of the batch), with a
# screen shake and an impact burst.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [0, 0.1], [1, 0.1], [2, 0.1],
               [3, 0.1], [4, 0.1], [5, 0.5], [6, 0.1], [7, 0.1], [8, 0.1], [7, 0.1], [8, 0.1],
               [7, 0.1], [8, 0.1], [7, 0.1], [8, 0.1], [7, 0.1], [8, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/explosion', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 2, 2),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/explosion'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Global effects (screen shake, impact burst) must live on the user side: the engine duplicates
# target-side animations for each target in double battles.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(1.1), ya.battle_screen_shake(10, 0.08, 6))
)

# Timed to the flash frame (1.1s), not to the sound, which detonates immediately.
animation_user = ya.parallel(animation_user, ya.impact_burst(:user, delay: 1.15, count: 26, duration: 0.6, radius: 80, tone: [1, 0.5, 0.1]))

Battle::MoveAnimation.register_specific_animation(:explosion, :first_use, animation_user, animation_target)
