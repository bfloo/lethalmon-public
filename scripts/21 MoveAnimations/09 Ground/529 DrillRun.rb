ya = Yuki::Animation
# Drill Run — a drill bores into the target while the user lunges forward.
# The anchor point and sprite sheet differ depending on the user's battle side.
frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [2, 0.12], [3, 0.12], [2, 0.12], [3, 0.12]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/drill_run'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.parallel(
  ya.user_bank_relative_animation([
    build_bank.call('moves/drill_run_0', -20, 90), # bank 0 (player side)
    build_bank.call('moves/drill_run_1', 120, 40)  # bank 1 (enemy side)
  ]),
  ya.player(ya.wait(0.3), ya.user_lunge(0.35, 22, -11))
)
animation_target = ya.wait(0.1)

# Sparks burst once the drill has spun for two frames.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.36, tone: [0.85, 0.7, 0.45]))

Battle::MoveAnimation.register_specific_animation(:drill_run, :first_use, animation_user, animation_target)
