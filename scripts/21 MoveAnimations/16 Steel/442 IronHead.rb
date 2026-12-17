ya = Yuki::Animation
# Iron Head — a steel-hard headfirst charge, with the user lunging forward.
animation_user = ya.user_lunge(0.35, 26, -13)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/iron_head', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/iron_head'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.2, tone: [0.75, 0.85, 1]))

Battle::MoveAnimation.register_specific_animation(:iron_head, :first_use, animation_user, animation_target)
