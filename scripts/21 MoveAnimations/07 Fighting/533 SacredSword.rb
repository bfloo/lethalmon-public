ya = Yuki::Animation
# Sacred Sword — the blade slashes through the target ignoring its stat changes, with the user's lunge.
animation_user = ya.player(ya.wait(0.175), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/sacred_sword', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.85, 0.85),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/sacred_sword'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Orange impact sparks, matching Karate Chop and Close Combat.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.24, tone: [1, 0.65, 0.2]))

Battle::MoveAnimation.register_specific_animation(:sacred_sword, :first_use, animation_user, animation_target)
