ya = Yuki::Animation
# Earth Power — an eruption from the ground beneath the target, plus a light screen shake.
animation_user = ya.player(
  ya.wait(0.2),
  ya.battle_screen_shake(8, 0.2, 3)
)

frame_waits = [[0, 0.25], [1, 0.15], [2, 0.25], [3, 0.15], [4, 0.25], [5, 0.15], [6, 0.15], [7, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/earth_power', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/earth_power'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:earth_power, :first_use, animation_user, animation_target)
