ya = Yuki::Animation
# Brick Break — sprite-sheet chop on the target.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.075], [0, 0.075], [1, 0.075], [0, 0.075], [2, 0.075], [3, 0.075], [4, 0.1],
               [5, 0.1], [6, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/brick_break', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/brick_break'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Impact burst timed to the frame where the chop actually lands, not the windup.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.55, tone: [1, 0.65, 0.2]))

Battle::MoveAnimation.register_specific_animation(:brick_break, :first_use, animation_user, animation_target)
