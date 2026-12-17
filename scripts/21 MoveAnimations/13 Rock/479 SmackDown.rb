ya = Yuki::Animation
# Smack Down — a projectile pins the target to the ground.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.055], [1, 0.075], [2, 0.075], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.055],
               [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.055], [12, 0.055], [13, 0.055], [14, 0.1], [15, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/smack_down', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/smack_down'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:smack_down, :first_use, animation_user, animation_target)
