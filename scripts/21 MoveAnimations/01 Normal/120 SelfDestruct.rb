ya = Yuki::Animation
# Self-Destruct — the user explodes, with a strong screen shake and an impact burst.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.065], [1, 0.065], [2, 0.065], [3, 0.065], [4, 0.065], [5, 0.065], [6, 0.065], [7, 0.065],
               [8, 0.065], [9, 0.065]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/self_destruct', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.5, 1.5),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/self_destruct'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Global effects (screen shake, impact burst) must live on the user side: the engine duplicates
# target-side animations for each target in double battles.
animation_user = ya.parallel(
  main_animation,
  ya.battle_screen_shake(10, 0.08, 6)
)

animation_user = ya.parallel(animation_user, ya.impact_burst(:user, delay: 0.25, count: 26, duration: 0.6, radius: 80, tone: [1, 0.5, 0.1]))

Battle::MoveAnimation.register_specific_animation(:self_destruct, :first_use, animation_user, animation_target)
