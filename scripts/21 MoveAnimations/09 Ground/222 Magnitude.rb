ya = Yuki::Animation
# Magnitude — cracks open under each target, plus a screen shake. Reuses the Earthquake sheet.
animation_user = ya.player(ya.se_play('moves/magnitude'), ya.battle_screen_shake(6, 0.2125, 4))

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.2], [0, 0.075], [1, 0.075], [2, 0.075], [3, 0.2]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/earthquake', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 165]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:magnitude, :first_use, animation_user, animation_target)
