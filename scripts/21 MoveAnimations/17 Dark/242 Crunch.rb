ya = Yuki::Animation
# Crunch — powerful jaws grind down on the target.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.045], [1, 0.045], [2, 0.045], [3, 0.045], [4, 0.045], [5, 0.045], [6, 0.045], [7, 0.045],
               [8, 0.045], [9, 0.045], [10, 0.045], [11, 0.045], [12, 0.045], [13, 0.045], [14, 0.08]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/crunch', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/crunch'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:crunch, :first_use, animation_user, animation_target)
