ya = Yuki::Animation
# Shadow Claw — a ghostly claw strike on the target, with the user lunging forward.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/shadow_claw', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/shadow_claw'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:shadow_claw, :first_use, animation_user, animation_target)
