ya = Yuki::Animation
# Earthquake — cracks open under each target, plus a vertical screen shake (see
# 00 Helpers/001 ScreenShake.rb for the background margin handling). The shake lives in the user
# animation so it only plays once, even in double battles.
SHAKE_STEP = 0.2125
SHAKE_COUNT = 12
SHAKE_AMPLITUDE = 5

animation_user = ya.player(
  ya.se_play('moves/earthquake'),
  ya.battle_screen_shake(SHAKE_COUNT, SHAKE_STEP, SHAKE_AMPLITUDE)
)

cycle = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.2]]
sprite_frames = (cycle * 6).flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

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

Battle::MoveAnimation.register_specific_animation(:earthquake, :first_use, animation_user, animation_target)
