ya = Yuki::Animation
# Ice Hammer — the ice hammer slams down and shatters, with the user's lunge, target knockback
# and a screen shake (5 frames, 104x192).
animation_user = ya.parallel(ya.wait(0.1),
  ya.player(ya.wait(0.35), ya.user_lunge(0.35, 22, -11)),
  ya.player(ya.wait(0.4), ya.target_lunge(0.3, 12, -6)),
  ya.player(ya.wait(0.42), ya.battle_screen_shake(4, 0.07, 3))
)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.15], [4, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/ice_hammer', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/ice_hammer'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Impact burst (00 Helpers/006 ImpactBurst.rb): timed to frame 3, when the hammer shatters the
# ice, in sync with the target's knockback and the screen shake.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.42, tone: [0.4, 0.75, 1]))

Battle::MoveAnimation.register_specific_animation(:ice_hammer, :first_use, animation_user, animation_target)
