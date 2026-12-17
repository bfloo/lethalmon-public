ya = Yuki::Animation
# Twister — a draconic gale wraps around each target.
# Multi-target move: the SE lives on the user side so it plays only once.
animation_user = ya.se_play('moves/twister')

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1],
               [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/twister', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:twister, :first_use, animation_user, animation_target)
