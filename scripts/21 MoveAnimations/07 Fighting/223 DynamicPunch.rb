ya = Yuki::Animation
# Dynamic Punch — sprite-sheet punch impact on the target, plus the user's lunge.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dynamic_punch', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/dynamic_punch'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Dynamic Punch guarantees confusion; the status tone follows the punch's impact.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.35), ya.status_tone(0.8, :target, :confusion)))

Battle::MoveAnimation.register_specific_animation(:dynamic_punch, :first_use, animation_user, animation_target)
