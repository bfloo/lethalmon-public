ya = Yuki::Animation
# Crabhammer — the claw hammers down in a burst of water, with a lunge, target compression and
# screen shake (4 frames, 104x192). High critical-hit rate.
animation_user = ya.parallel(ya.wait(0.1),
  ya.player(ya.wait(0.255), ya.user_lunge(0.35, 22, -11)),
  ya.player(ya.wait(0.3), ya.compress(0.25, :target, 0.15, -0.4)),
  ya.player(ya.wait(0.3), ya.battle_screen_shake(3, 0.06, 2))
)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.12], [3, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/crabhammer', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1.5, 1.5),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/crabhammer'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Impact burst delayed to frame 2 (0.30s), when the claw actually lands.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.32, tone: [0.55, 0.85, 1]))

Battle::MoveAnimation.register_specific_animation(:crabhammer, :first_use, animation_user, animation_target)
