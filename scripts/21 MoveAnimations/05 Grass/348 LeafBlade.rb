ya = Yuki::Animation
# Leaf Blade — leaf blade slashing the target, with a lunge from the user (12 frames of 208x192).
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [8, 0.1], [9, 0.12], [10, 0.15], [11, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/leaf_blade', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.85, 0.85),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/leaf_blade'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:leaf_blade, :first_use, animation_user, animation_target)
